# Blockchain-Based Public Parking and Transportation Management System

A comprehensive smart contract system for managing municipal parking operations on the Stacks blockchain using Clarity.

## Overview

This system consists of five interconnected smart contracts that handle different aspects of public parking management:

1. **Parking Meter Revenue Tracking** - Records payments and maintenance needs
2. **Parking Violation Processing** - Issues tickets and tracks fine payments
3. **Public Garage Capacity Monitoring** - Real-time availability tracking
4. **Handicapped Parking Enforcement** - Accessible space management
5. **Parking Permit Management** - Residential and business permit system

## Features

### Parking Meter Revenue Contract
- Track parking payments by meter ID
- Record maintenance requests and status
- Generate revenue reports
- Monitor meter operational status

### Parking Violations Contract
- Issue parking tickets with violation details
- Process fine payments
- Track violation history
- Manage dispute resolution

### Garage Capacity Contract
- Real-time capacity monitoring
- Entry/exit tracking
- Availability reporting
- Peak usage analytics

### Handicapped Enforcement Contract
- Monitor accessible parking space usage
- Validate handicapped permits
- Track violations and compliance
- Maintenance scheduling for accessible features

### Parking Permits Contract
- Issue residential and business permits
- Track permit validity and renewals
- Manage permit transfers
- Zone-based permit management

## Contract Architecture

Each contract is designed to be:
- **Self-contained**: No cross-contract dependencies
- **Transparent**: All operations recorded on-chain
- **Secure**: Role-based access control
- **Efficient**: Optimized for gas usage

## Data Structures

### Common Data Types
- **meter-id**: uint (unique identifier for parking meters)
- **permit-id**: uint (unique identifier for permits)
- **violation-id**: uint (unique identifier for violations)
- **garage-id**: uint (unique identifier for parking garages)
- **space-id**: uint (unique identifier for parking spaces)

### Access Control
- **contract-owner**: Principal with administrative privileges
- **authorized-operators**: Principals with operational access
- **meter-technicians**: Principals authorized for maintenance

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm for testing
- Stacks wallet for deployment

### Installation

\`\`\`bash
git clone <repository-url>
cd parking-management-system
npm install
\`\`\`

### Testing

\`\`\`bash
npm test
\`\`\`

### Deployment

\`\`\`bash
clarinet deploy --testnet
\`\`\`

## Usage Examples

### Recording a Parking Payment
\`\`\`clarity
(contract-call? .parking-meter-revenue record-payment u1001 u500 "2024-01-15T10:30:00Z")
\`\`\`

### Issuing a Parking Violation
\`\`\`clarity
(contract-call? .parking-violations issue-ticket 'SP1234... u1001 "EXPIRED_METER" u2500)
\`\`\`

### Checking Garage Capacity
\`\`\`clarity
(contract-call? .garage-capacity get-availability u501)
\`\`\`

## Security Considerations

- All administrative functions require contract owner authorization
- Payment processing includes validation checks
- Permit verification prevents unauthorized usage
- Audit trails maintained for all transactions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For technical support or questions, please open an issue in the repository.
