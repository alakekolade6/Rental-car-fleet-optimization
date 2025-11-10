# Rental Car Fleet Optimization

A blockchain-based transportation platform for managing vehicle distribution, maintenance scheduling, and dynamic pricing across rental locations.

## Overview

The Rental Car Fleet Optimization system is a smart contract solution built on the Stacks blockchain using Clarity. It provides a decentralized platform for managing rental vehicle operations, including:

- **Vehicle Fleet Management**: Track vehicle inventory, status, and location distribution
- **Maintenance Scheduling**: Automated maintenance tracking and scheduling based on mileage and time
- **Dynamic Pricing**: Adjust rental rates based on demand, availability, and location
- **Utilization Tracking**: Monitor vehicle usage patterns and optimize fleet deployment
- **Reservation Management**: Handle bookings, cancellations, and vehicle assignments

## Features

### Vehicle Management
- Register and track vehicles with unique identifiers
- Monitor vehicle status (available, rented, maintenance, retired)
- Track mileage, condition, and location for each vehicle
- Support for multiple vehicle classes and types

### Maintenance Operations
- Schedule preventive maintenance based on mileage thresholds
- Track maintenance history and costs
- Automatic status updates for vehicles requiring service
- Maintenance completion verification and vehicle release

### Dynamic Pricing Engine
- Real-time price adjustments based on fleet utilization
- Location-based pricing strategies
- Seasonal and demand-based rate modifications
- Support for promotional pricing and discounts

### Reservation System
- Create and manage customer reservations
- Vehicle allocation based on availability and class
- Reservation cancellation and modification
- Automatic vehicle status updates upon rental and return

### Analytics & Reporting
- Fleet utilization metrics
- Revenue tracking per vehicle and location
- Maintenance cost analysis
- Demand forecasting data

## Smart Contract Architecture

The system is built using a single, comprehensive Clarity smart contract that handles all core functionality without cross-contract calls or trait dependencies.

### Key Data Structures

- **Vehicles Map**: Stores complete vehicle information including identification, status, location, and operational metrics
- **Reservations Map**: Manages booking details, customer information, and rental periods
- **Maintenance Records**: Tracks service history and scheduled maintenance
- **Pricing Rules**: Defines dynamic pricing parameters by location and vehicle class
- **Utilization Stats**: Aggregates fleet performance and usage statistics

### Core Functions

#### Administrative Functions
- `register-vehicle`: Add new vehicles to the fleet
- `update-vehicle-status`: Modify vehicle operational status
- `set-pricing-rule`: Configure dynamic pricing parameters
- `retire-vehicle`: Remove vehicles from active fleet

#### Operational Functions
- `create-reservation`: Book a vehicle for specified dates
- `complete-rental`: Process vehicle return and update records
- `schedule-maintenance`: Create maintenance appointments
- `complete-maintenance`: Mark maintenance as finished and release vehicle
- `adjust-pricing`: Modify rates based on demand analysis

#### Query Functions
- `get-vehicle-info`: Retrieve complete vehicle details
- `get-reservation`: Access booking information
- `get-available-vehicles`: List vehicles ready for rental
- `calculate-rental-cost`: Compute total rental charges
- `get-fleet-utilization`: Analyze overall fleet performance

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Contract Size**: 150+ lines of production code
- **Data Integrity**: Immutable transaction history with transparent operations
- **Access Control**: Role-based permissions for administrative functions

## Use Cases

### Rental Car Companies
- Multi-location fleet management
- Automated maintenance coordination
- Revenue optimization through dynamic pricing
- Centralized reservation system

### Vehicle Sharing Services
- Peer-to-peer vehicle rental coordination
- Transparent pricing and availability
- Automated payment processing
- Usage-based maintenance scheduling

### Fleet Operators
- Commercial vehicle tracking
- Utilization optimization
- Maintenance cost reduction
- Data-driven vehicle acquisition decisions

## Security Features

- Principal-based authentication for sensitive operations
- Input validation for all transaction parameters
- State consistency checks before operations
- Protection against double-booking and over-allocation
- Immutable audit trail for compliance

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment
- Node.js for testing framework

### Installation

```bash
# Clone the repository
git clone https://github.com/alakekolade6/Rental-car-fleet-optimization.git

# Navigate to project directory
cd Rental-car-fleet-optimization

# Install dependencies
npm install

# Run contract checks
clarinet check

# Execute tests
clarinet test
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Testing

The contract includes comprehensive unit tests covering:
- Vehicle registration and status management
- Reservation creation and completion
- Maintenance scheduling workflows
- Dynamic pricing calculations
- Edge cases and error conditions

Run tests using:
```bash
clarinet test
```

## Development Workflow

1. Main branch contains stable releases and documentation
2. Development branch for active contract development
3. Feature branches for specific enhancements
4. Pull requests required for merging to main

## Future Enhancements

- Integration with IoT devices for real-time vehicle telemetry
- Machine learning models for demand prediction
- Multi-token support for payment processing
- Cross-chain vehicle transfer capabilities
- Enhanced analytics dashboard
- Customer loyalty program integration

## Contributing

Contributions are welcome! Please follow the standard fork-and-pull request workflow.

## License

MIT License - see LICENSE file for details

## Contact

For questions or support, please open an issue on the GitHub repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language, leveraging the security and transparency of Bitcoin-anchored transactions.
