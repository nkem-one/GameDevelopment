# GameDevelopment

A multi-signature wallet smart contract for game funding requiring both developer and publisher approval for fund disbursement on the Stacks blockchain.

## Overview

GameDevelopment is a Clarity smart contract that implements a multi-signature wallet system specifically designed for game development funding. The contract ensures that both developers and publishers must approve proposals before funds can be disbursed, providing a secure and transparent mechanism for managing game development budgets.

## Features

- **Multi-Signature Approval System**: Requires approval from both developer and publisher roles before fund execution
- **Proposal-Based Fund Management**: All fund disbursements must go through a proposal and approval workflow
- **Deposit Tracking**: Maintains records of deposits made by contributors
- **Role-Based Access Control**: Separate developer and publisher roles with specific permissions
- **Proposal History**: Comprehensive tracking of all proposals including status and approval state
- **Emergency Withdraw**: Contract owner can withdraw funds in emergency situations
- **Balance Queries**: Real-time visibility into contract and individual deposit balances

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Version**: 1.0.0
- **Clarity Version**: 2
- **Epoch**: 2.5

## Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI tool
- [Stacks Wallet](https://www.hiro.so/wallet) - For interacting with deployed contracts
- Node.js (optional, for additional tooling)

## Installation

### 1. Clone the Repository

```bash
git clone <repository-url>
cd GameDevelopment
```

### 2. Install Clarinet

Follow the [Clarinet installation guide](https://docs.hiro.so/clarinet/installation) for your operating system.

### 3. Verify Installation

```bash
cd GameDevelopment_contract
clarinet --version
```

### 4. Check Contract Syntax

```bash
clarinet check
```

## Project Structure

```
GameDevelopment/
├── README.md
└── GameDevelopment_contract/
    ├── Clarinet.toml
    ├── contracts/
    │   └── GameDevelopment.clar
    └── settings/
        ├── Devnet.toml
        ├── Testnet.toml
        └── Mainnet.toml
```

## Contract Functions

### Read-Only Functions

#### `get-developer`
Returns the current developer principal.

```clarity
(get-developer)
```

**Returns**: `(response principal uint)`

#### `get-publisher`
Returns the current publisher principal.

```clarity
(get-publisher)
```

**Returns**: `(response principal uint)`

#### `get-proposal`
Retrieves details of a specific proposal by ID.

```clarity
(get-proposal proposal-id)
```

**Parameters**:
- `proposal-id` (uint): The ID of the proposal to retrieve

**Returns**: `(response (optional proposal-data) uint)`

#### `get-contract-balance`
Returns the total STX balance held by the contract.

```clarity
(get-contract-balance)
```

**Returns**: `(response uint uint)`

#### `get-deposit`
Returns the deposit amount for a specific account.

```clarity
(get-deposit account)
```

**Parameters**:
- `account` (principal): The principal to query

**Returns**: `(response uint uint)`

#### `get-proposal-count`
Returns the total number of proposals created.

```clarity
(get-proposal-count)
```

**Returns**: `(response uint uint)`

#### `is-proposal-approved`
Checks if a proposal has been approved by both developer and publisher.

```clarity
(is-proposal-approved proposal-id)
```

**Parameters**:
- `proposal-id` (uint): The ID of the proposal to check

**Returns**: `(response bool uint)`

### Public Functions

#### `set-developer`
Sets a new developer principal (owner only).

```clarity
(set-developer new-developer)
```

**Parameters**:
- `new-developer` (principal): The new developer principal

**Returns**: `(response bool uint)`

**Authorization**: Contract owner only

#### `set-publisher`
Sets a new publisher principal (owner only).

```clarity
(set-publisher new-publisher)
```

**Parameters**:
- `new-publisher` (principal): The new publisher principal

**Returns**: `(response bool uint)`

**Authorization**: Contract owner only

#### `deposit`
Deposits STX into the contract.

```clarity
(deposit amount)
```

**Parameters**:
- `amount` (uint): The amount of STX to deposit (in microSTX)

**Returns**: `(response bool uint)`

**Authorization**: Any principal

#### `create-proposal`
Creates a new funding proposal.

```clarity
(create-proposal recipient amount description)
```

**Parameters**:
- `recipient` (principal): The principal to receive funds
- `amount` (uint): The amount of STX to disburse (in microSTX)
- `description` (string-ascii 256): Description of the proposal

**Returns**: `(response uint uint)` - Returns the new proposal ID

**Authorization**: Developer or publisher only

#### `approve-proposal`
Approves a proposal (developer or publisher).

```clarity
(approve-proposal proposal-id)
```

**Parameters**:
- `proposal-id` (uint): The ID of the proposal to approve

**Returns**: `(response bool uint)`

**Authorization**: Developer or publisher only

**Note**: Each role can only approve once per proposal

#### `execute-proposal`
Executes an approved proposal, transferring funds to the recipient.

```clarity
(execute-proposal proposal-id)
```

**Parameters**:
- `proposal-id` (uint): The ID of the proposal to execute

**Returns**: `(response bool uint)`

**Authorization**: Developer or publisher only

**Requirements**:
- Proposal must be approved by both developer and publisher
- Contract must have sufficient balance
- Proposal must not already be executed

#### `emergency-withdraw`
Withdraws all contract funds to the contract owner (emergency only).

```clarity
(emergency-withdraw)
```

**Returns**: `(response uint uint)` - Returns the withdrawn amount

**Authorization**: Contract owner only

## Usage Examples

### Example 1: Setting Up Roles

```clarity
;; Set the developer
(contract-call? .GameDevelopment set-developer 'ST1DEVELOPER...)

;; Set the publisher
(contract-call? .GameDevelopment set-publisher 'ST1PUBLISHER...)
```

### Example 2: Depositing Funds

```clarity
;; Deposit 1000 STX (1,000,000,000 microSTX)
(contract-call? .GameDevelopment deposit u1000000000)
```

### Example 3: Creating and Approving a Proposal

```clarity
;; Create a proposal (as developer or publisher)
(contract-call? .GameDevelopment create-proposal
    'ST1RECIPIENT...
    u500000000  ;; 500 STX
    "Payment for milestone 1 completion"
)

;; Developer approves (returns proposal ID 1)
(contract-call? .GameDevelopment approve-proposal u1)

;; Publisher approves
(contract-call? .GameDevelopment approve-proposal u1)

;; Execute the proposal (requires both approvals)
(contract-call? .GameDevelopment execute-proposal u1)
```

### Example 4: Checking Proposal Status

```clarity
;; Get proposal details
(contract-call? .GameDevelopment get-proposal u1)

;; Check if proposal is fully approved
(contract-call? .GameDevelopment is-proposal-approved u1)

;; Get contract balance
(contract-call? .GameDevelopment get-contract-balance)
```

## Deployment Guide

### Local Development (Devnet)

1. **Start Clarinet Console**:
   ```bash
   cd GameDevelopment_contract
   clarinet console
   ```

2. **Deploy and Test**:
   ```clarity
   ;; Contracts are automatically deployed in console
   ;; Test functions interactively
   (contract-call? .GameDevelopment get-developer)
   ```

### Testnet Deployment

1. **Configure Testnet Settings**:
   Edit `settings/Testnet.toml` if needed.

2. **Deploy to Testnet**:
   ```bash
   clarinet deployments generate --testnet
   clarinet deployments apply -p <deployment-plan>
   ```

3. **Verify Deployment**:
   Use Stacks Explorer to verify the contract deployment.

### Mainnet Deployment

1. **Audit the Contract**:
   Ensure the contract has been thoroughly tested and audited.

2. **Configure Mainnet Settings**:
   Review `settings/Mainnet.toml`.

3. **Deploy to Mainnet**:
   ```bash
   clarinet deployments generate --mainnet
   clarinet deployments apply -p <deployment-plan>
   ```

4. **Initialize Contract**:
   After deployment, set the developer and publisher roles immediately.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action requires contract owner authorization |
| u101 | err-not-authorized | Caller is not authorized (not developer or publisher) |
| u102 | err-proposal-not-found | Proposal ID does not exist |
| u103 | err-already-approved | The caller has already approved this proposal |
| u104 | err-proposal-not-approved | Proposal has not received all required approvals |
| u105 | err-proposal-already-executed | Proposal has already been executed |
| u106 | err-insufficient-balance | Contract has insufficient balance |
| u107 | err-invalid-amount | Amount must be greater than zero |
| u108 | err-role-already-assigned | Principal is already assigned to another role |
| u109 | err-transfer-failed | STX transfer operation failed |

## Security Considerations

### Multi-Signature Requirement
- All fund disbursements require approval from both developer and publisher
- Prevents unilateral fund access by a single party
- Provides checks and balances in the funding process

### Role Separation
- Developer and publisher must be different principals
- Contract owner has special privileges (role assignment, emergency withdrawal)
- Each role can only approve a proposal once

### Proposal Integrity
- Proposals cannot be modified after creation
- Executed proposals cannot be re-executed
- All proposals are tracked with creation timestamp

### Emergency Procedures
- Contract owner can execute emergency withdrawal
- Use emergency withdraw only in critical situations
- Consider multi-sig ownership for production deployments

### Best Practices

1. **Role Assignment**:
   - Set developer and publisher roles immediately after deployment
   - Use trusted principals for both roles
   - Consider using multi-sig wallets as role holders

2. **Proposal Management**:
   - Include detailed descriptions in proposals
   - Verify recipient addresses before creating proposals
   - Check contract balance before creating proposals

3. **Testing**:
   - Test all functions thoroughly on devnet/testnet
   - Simulate various approval scenarios
   - Test error conditions and edge cases

4. **Monitoring**:
   - Monitor proposal creation and execution
   - Track contract balance regularly
   - Maintain off-chain records of proposals

5. **Upgrades**:
   - This contract is immutable once deployed
   - Plan for potential migration strategies if upgrades are needed
   - Consider implementing a contract versioning strategy

## Testing

### Run Contract Checks

```bash
cd GameDevelopment_contract
clarinet check
```

### Interactive Testing

```bash
clarinet console
```

Example test sequence:
```clarity
;; Check initial state
(contract-call? .GameDevelopment get-developer)
(contract-call? .GameDevelopment get-contract-balance)

;; Test deposit
(contract-call? .GameDevelopment deposit u1000000000)

;; Test proposal workflow
(contract-call? .GameDevelopment create-proposal tx-sender u500000000 "Test proposal")
(contract-call? .GameDevelopment get-proposal u1)
```

## Workflow Diagram

```
1. Contract Deployment
   ↓
2. Set Developer & Publisher Roles (Owner)
   ↓
3. Deposit Funds (Anyone)
   ↓
4. Create Proposal (Developer/Publisher)
   ↓
5. Developer Approves Proposal
   ↓
6. Publisher Approves Proposal
   ↓
7. Execute Proposal (Developer/Publisher)
   ↓
8. Funds Transferred to Recipient
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

Please specify the license for this project.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Changelog

### Version 1.0.0
- Initial release
- Multi-signature wallet functionality
- Proposal-based fund management
- Role-based access control
- Emergency withdrawal feature
