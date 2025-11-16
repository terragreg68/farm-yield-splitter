
A blockchain-based smart contract system for agricultural cooperatives that automates the distribution of harvest earnings among farm co-op members based on their contributions and ownership stakes.

## Overview

This Clarity smart contract enables farming cooperatives to manage member registrations, track contribution shares, record harvest events, and automatically split revenue among members according to their participation levels. The system provides transparent, immutable records of all transactions and distributions.

## Core Features

### Member Management
- Register new cooperative members with initial share allocations
- Update member share percentages as contributions change
- Remove inactive members from the cooperative
- Track total active membership count

### Share Distribution System
- Define member ownership stakes using percentage-based shares
- Automatically validate that total shares equal 100%
- Adjust individual member allocations dynamically
- Maintain accurate share calculations across all operations

### Harvest Recording
- Log harvest events with unique identifiers
- Record total revenue generated from each harvest
- Track harvest dates and associated earnings
- Maintain complete harvest history

### Automated Payment Distribution
- Calculate individual member payouts based on share percentages
- Process bulk distributions in a single transaction
- Provide withdrawal mechanism for members to claim earnings
- Track pending and claimed amounts per member

### Administrative Controls
- Designated contract owner with administrative privileges
- Emergency pause functionality for critical situations
- Owner transfer capability for governance transitions
- Protected functions requiring owner authorization

## Technical Specifications

- **Language**: Clarity
- **Blockchain**: Stacks
- **Development Tool**: Clarinet
- **Contract Type**: Single-file implementation

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for testing)

### Installation

```bash
# Clone or navigate to project directory
cd farm-yield-splitter

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Functions

### Public Functions
- `register-member`: Add new cooperative member
- `update-member-shares`: Modify member ownership percentage
- `remove-member`: Deactivate member from cooperative
- `record-harvest`: Log new harvest event with revenue
- `distribute-harvest-earnings`: Process payment splits to all members
- `withdraw-earnings`: Allow members to claim available funds
- `toggle-pause`: Enable/disable contract operations
- `transfer-ownership`: Change contract administrator

### Read-Only Functions
- `get-member-info`: Retrieve member details and share percentage
- `get-member-balance`: Check available earnings for withdrawal
- `get-harvest-details`: View specific harvest information
- `get-total-members`: Count active cooperative members
- `get-contract-balance`: View total contract holdings
- `is-paused`: Check contract operational status
- `get-owner`: Identify current contract administrator

## Use Cases

1. **Small Family Farms**: Multiple family members pool resources and split profits fairly
2. **Community Gardens**: Neighborhood cooperatives share collective harvest revenue
3. **Agricultural Partnerships**: Business partners automate profit distribution
4. **Worker-Owned Farms**: Employee cooperatives receive earnings based on contribution levels
5. **Organic Co-ops**: Specialty farming groups manage shared income transparently

## Security Features

- Owner-only access to critical administrative functions
- Pause mechanism for emergency situations
- Input validation on all public functions
- Safe arithmetic operations to prevent overflow
- Member verification before distribution processing

## Development

### Running Checks
```bash
clarinet check
```

### Testing
```bash
clarinet test
```

## License

MIT License - See LICENSE file for details

## Contributing

Contributions welcome. Please submit pull requests with clear descriptions of changes.

## Support

For questions or issues, please open a GitHub issue in the project repository.
