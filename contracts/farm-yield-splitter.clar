;; Cooperative Farming Yield Auto-Splitter
;; A smart contract for automatically splitting harvest earnings among farm co-op members

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-shares (err u103))
(define-constant err-insufficient-balance (err u104))
(define-constant err-invalid-amount (err u105))
(define-constant err-member-inactive (err u106))
(define-constant err-paused (err u107))
(define-constant err-shares-exceed-100 (err u108))
(define-constant err-unauthorized (err u109))
(define-constant err-harvest-not-found (err u110))
(define-constant err-already-distributed (err u111))
(define-constant err-no-balance (err u112))

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var total-members uint u0)
(define-data-var total-shares uint u0)
(define-data-var harvest-counter uint u0)
(define-data-var owner principal contract-owner)

;; Data Maps
(define-map members
  principal
  {
    shares: uint,
    active: bool,
    pending-earnings: uint,
    total-earned: uint,
    joined-at: uint
  }
)

(define-map member-list
  uint
  principal
)

(define-map harvests
  uint
  {
    total-amount: uint,
    harvest-date: uint,
    distributed: bool,
    distribution-count: uint
  }
)

;; Private Functions

(define-private (is-contract-owner)
  (is-eq tx-sender (var-get owner))
)

(define-private (validate-shares (shares uint))
  (and (> shares u0) (<= shares u100))
)

(define-private (calculate-payout (amount uint) (shares uint))
  (/ (* amount shares) u100)
)

(define-private (get-member-by-index (index uint))
  (map-get? member-list index)
)

(define-private (distribute-to-member (member-principal principal) (harvest-amount uint))
  (let
    (
      (member-data (unwrap! (map-get? members member-principal) false))
      (member-shares (get shares member-data))
      (payout (calculate-payout harvest-amount member-shares))
    )
    (if (get active member-data)
      (begin
        (map-set members
          member-principal
          (merge member-data {
            pending-earnings: (+ (get pending-earnings member-data) payout),
            total-earned: (+ (get total-earned member-data) payout)
          })
        )
        true
      )
      false
    )
  )
)

(define-private (process-distribution (index uint) (harvest-amount uint))
  (let
    (
      (member-principal (get-member-by-index index))
    )
    (match member-principal
      member-address
      (distribute-to-member member-address harvest-amount)
      false
    )
  )
)

;; Read-Only Functions

(define-read-only (get-member-info (member principal))
  (map-get? members member)
)

(define-read-only (get-member-balance (member principal))
  (match (map-get? members member)
    member-data (ok (get pending-earnings member-data))
    err-not-found
  )
)

(define-read-only (get-harvest-details (harvest-id uint))
  (map-get? harvests harvest-id)
)

(define-read-only (get-total-members)
  (ok (var-get total-members))
)

(define-read-only (get-total-shares)
  (ok (var-get total-shares))
)

(define-read-only (get-harvest-count)
  (ok (var-get harvest-counter))
)

(define-read-only (get-contract-balance)
  (ok (stx-get-balance (as-contract tx-sender)))
)

(define-read-only (is-paused)
  (ok (var-get contract-paused))
)

(define-read-only (get-owner)
  (ok (var-get owner))
)

(define-read-only (is-member-active (member principal))
  (match (map-get? members member)
    member-data (ok (get active member-data))
    err-not-found
  )
)

(define-read-only (get-member-shares (member principal))
  (match (map-get? members member)
    member-data (ok (get shares member-data))
    err-not-found
  )
)

;; Public Functions

(define-public (register-member (member principal) (shares uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (is-none (map-get? members member)) err-already-exists)
    (asserts! (validate-shares shares) err-invalid-shares)
    (asserts! (<= (+ (var-get total-shares) shares) u100) err-shares-exceed-100)
    
    (let
      (
        (current-members (var-get total-members))
      )
      (map-set members
        member
        {
          shares: shares,
          active: true,
          pending-earnings: u0,
          total-earned: u0,
          joined-at: stacks-block-height
        }
      )
      (map-set member-list current-members member)
      (var-set total-members (+ current-members u1))
      (var-set total-shares (+ (var-get total-shares) shares))
      (ok true)
    )
  )
)

(define-public (update-member-shares (member principal) (new-shares uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (validate-shares new-shares) err-invalid-shares)
    
    (let
      (
        (member-data (unwrap! (map-get? members member) err-not-found))
        (old-shares (get shares member-data))
        (current-total (var-get total-shares))
        (new-total (+ (- current-total old-shares) new-shares))
      )
      (asserts! (<= new-total u100) err-shares-exceed-100)
      (asserts! (get active member-data) err-member-inactive)
      
      (map-set members
        member
        (merge member-data { shares: new-shares })
      )
      (var-set total-shares new-total)
      (ok true)
    )
  )
)

(define-public (remove-member (member principal))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (is-contract-owner) err-owner-only)
    
    (let
      (
        (member-data (unwrap! (map-get? members member) err-not-found))
        (member-shares (get shares member-data))
      )
      (asserts! (get active member-data) err-member-inactive)
      
      (map-set members
        member
        (merge member-data { active: false })
      )
      (var-set total-members (- (var-get total-members) u1))
      (var-set total-shares (- (var-get total-shares) member-shares))
      (ok true)
    )
  )
)

(define-public (record-harvest (amount uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (is-contract-owner) err-owner-only)
    (asserts! (> amount u0) err-invalid-amount)
    
    (let
      (
        (harvest-id (var-get harvest-counter))
      )
      (map-set harvests
        harvest-id
        {
          total-amount: amount,
          harvest-date: stacks-block-height,
          distributed: false,
          distribution-count: u0
        }
      )
      (var-set harvest-counter (+ harvest-id u1))
      (ok harvest-id)
    )
  )
)

(define-public (distribute-harvest-earnings (harvest-id uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (is-contract-owner) err-owner-only)
    
    (let
      (
        (harvest-data (unwrap! (map-get? harvests harvest-id) err-harvest-not-found))
        (harvest-amount (get total-amount harvest-data))
        (already-distributed (get distributed harvest-data))
        (total-member-count (var-get total-members))
      )
      (asserts! (not already-distributed) err-already-distributed)
      (asserts! (> total-member-count u0) err-not-found)
      
      ;; Process distributions for all members
      (process-distribution u0 harvest-amount)
      (if (>= u1 total-member-count)
        true
        (process-distribution u1 harvest-amount)
      )
      (if (>= u2 total-member-count)
        true
        (process-distribution u2 harvest-amount)
      )
      (if (>= u3 total-member-count)
        true
        (process-distribution u3 harvest-amount)
      )
      (if (>= u4 total-member-count)
        true
        (process-distribution u4 harvest-amount)
      )
      (if (>= u5 total-member-count)
        true
        (process-distribution u5 harvest-amount)
      )
      (if (>= u6 total-member-count)
        true
        (process-distribution u6 harvest-amount)
      )
      (if (>= u7 total-member-count)
        true
        (process-distribution u7 harvest-amount)
      )
      (if (>= u8 total-member-count)
        true
        (process-distribution u8 harvest-amount)
      )
      (if (>= u9 total-member-count)
        true
        (process-distribution u9 harvest-amount)
      )
      
      ;; Mark harvest as distributed
      (map-set harvests
        harvest-id
        (merge harvest-data {
          distributed: true,
          distribution-count: total-member-count
        })
      )
      (ok true)
    )
  )
)

(define-public (withdraw-earnings)
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    
    (let
      (
        (member-data (unwrap! (map-get? members tx-sender) err-not-found))
        (pending-amount (get pending-earnings member-data))
      )
      (asserts! (get active member-data) err-member-inactive)
      (asserts! (> pending-amount u0) err-no-balance)
      
      ;; Update member pending earnings to zero
      (map-set members
        tx-sender
        (merge member-data { pending-earnings: u0 })
      )
      
      ;; Transfer STX to member
      (as-contract (stx-transfer? pending-amount tx-sender (unwrap-panic (some tx-sender))))
    )
  )
)

(define-public (fund-contract (amount uint))
  (begin
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (> amount u0) err-invalid-amount)
    (stx-transfer? amount tx-sender (as-contract tx-sender))
  )
)

(define-public (toggle-pause)
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set contract-paused (not (var-get contract-paused)))
    (ok (var-get contract-paused))
  )
)

(define-public (transfer-ownership (new-owner principal))
  (begin
    (asserts! (is-contract-owner) err-owner-only)
    (var-set owner new-owner)
    (ok true)
  )
)

;; title: farm-yield-splitter
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

