# CityDAO

A decentralized autonomous organization for managing city infrastructure proposals and enabling community-driven decision making through on-chain voting on the Stacks blockchain.

## Overview

CityDAO is a smart contract written in Clarity that provides a transparent, community-governed platform for urban planning coordination. Community members can propose infrastructure projects, vote on proposals, and collectively make decisions about city development initiatives.

## Features

- **Community Membership System**: Register as a community member with voting power
- **Proposal Creation**: Submit infrastructure proposals with detailed descriptions and categories
- **Democratic Voting**: Cast votes on active proposals with weighted voting power
- **Time-Bound Voting Periods**: Automatic voting period management (approximately 1 week)
- **Proposal Execution**: Execute proposals after voting period with automatic approval determination
- **Transparent Results**: Public access to proposal details, vote counts, and outcomes
- **Access Control**: Owner-managed voting power adjustments for members
- **Vote Integrity**: Prevention of double voting and vote tampering

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity v3
- **Contract Version**: 1.0.0
- **Minimum Votes Required**: 10 votes for proposal validity
- **Voting Period**: 1008 blocks (approximately 1 week at 10 minutes per block)
- **Default Voting Power**: 1 vote per registered member

## Project Structure

```
CityDAO/
├── CityDAO_contract/
│   ├── contracts/
│   │   └── CityDAO.clar          # Main smart contract
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml              # Clarinet configuration
│   └── package.json
└── README.md
```

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (optional, for development tools)
- [Stacks CLI](https://docs.stacks.co/docs/cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CityDAO
```

2. Navigate to the contract directory:
```bash
cd CityDAO_contract
```

3. Install dependencies (if applicable):
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register as a Community Member

Before participating in governance, users must register as community members:

```clarity
(contract-call? .CityDAO register-member)
```

### Create an Infrastructure Proposal

Registered members can create proposals for infrastructure projects:

```clarity
(contract-call? .CityDAO create-proposal
  "New Community Park"
  "Proposal to build a community park with playground equipment and green spaces in the downtown area. Estimated budget: 500,000 STX"
  "Parks & Recreation"
)
```

### Cast a Vote

Vote on active proposals (true for yes, false for no):

```clarity
;; Vote YES on proposal #1
(contract-call? .CityDAO cast-vote u1 true)

;; Vote NO on proposal #2
(contract-call? .CityDAO cast-vote u2 false)
```

### Execute a Proposal

After the voting period ends, anyone can execute the proposal to finalize results:

```clarity
(contract-call? .CityDAO execute-proposal u1)
```

### Query Proposal Information

Read proposal details and voting results:

```clarity
;; Get proposal details
(contract-call? .CityDAO get-proposal u1)

;; Get proposal results
(contract-call? .CityDAO get-proposal-results u1)

;; Check if voting is still active
(contract-call? .CityDAO is-voting-active u1)
```

### Query Member Information

Check member registration and voting power:

```clarity
(contract-call? .CityDAO get-member 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Read-Only Functions

#### `get-proposal`
```clarity
(define-read-only (get-proposal (proposal-id uint)))
```
Returns the complete details of a proposal including proposer, title, description, category, voting period, vote counts, and execution status.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal

**Returns:** Optional proposal object or none if not found

#### `get-vote`
```clarity
(define-read-only (get-vote (proposal-id uint) (voter principal)))
```
Retrieves the vote cast by a specific voter on a proposal.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal
- `voter`: The principal address of the voter

**Returns:** Optional vote record or none if no vote exists

#### `get-member`
```clarity
(define-read-only (get-member (member principal)))
```
Retrieves member information including voting power and join date.

**Parameters:**
- `member`: The principal address of the member

**Returns:** Optional member object or none if not registered

#### `get-proposal-count`
```clarity
(define-read-only (get-proposal-count))
```
Returns the total number of proposals created.

**Returns:** Response with current proposal count

#### `is-voting-active`
```clarity
(define-read-only (is-voting-active (proposal-id uint)))
```
Checks whether voting is still open for a specific proposal.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal

**Returns:** Response with boolean indicating voting status

#### `get-proposal-results`
```clarity
(define-read-only (get-proposal-results (proposal-id uint)))
```
Retrieves comprehensive voting results for a proposal.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal

**Returns:** Response with yes-votes, no-votes, total-votes, approved status, and executed status

### Public Functions

#### `register-member`
```clarity
(define-public (register-member))
```
Registers the caller as a community member with default voting power of 1.

**Returns:** Response with success boolean

#### `create-proposal`
```clarity
(define-public (create-proposal
  (title (string-ascii 100))
  (description (string-ascii 500))
  (category (string-ascii 50))))
```
Creates a new infrastructure proposal. Only registered members can create proposals.

**Parameters:**
- `title`: Proposal title (max 100 characters)
- `description`: Detailed proposal description (max 500 characters)
- `category`: Proposal category (max 50 characters)

**Returns:** Response with new proposal ID

**Errors:**
- `err-unauthorized (u104)`: Caller is not a registered member

#### `cast-vote`
```clarity
(define-public (cast-vote (proposal-id uint) (vote-yes bool)))
```
Casts a vote on an active proposal. Voting power is determined by member status.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal
- `vote-yes`: Boolean indicating yes (true) or no (false) vote

**Returns:** Response with success boolean

**Errors:**
- `err-not-found (u101)`: Proposal does not exist
- `err-unauthorized (u104)`: Caller is not a registered member
- `err-already-voted (u102)`: Caller has already voted on this proposal
- `err-voting-closed (u103)`: Voting period has ended

#### `execute-proposal`
```clarity
(define-public (execute-proposal (proposal-id uint)))
```
Executes a proposal after the voting period ends. Determines approval based on vote counts.

**Parameters:**
- `proposal-id`: The unique identifier of the proposal

**Returns:** Response with approval status (true if approved, false if rejected)

**Errors:**
- `err-not-found (u101)`: Proposal does not exist
- `err-proposal-active (u105)`: Voting period has not ended or proposal already executed
- `err-insufficient-votes (u106)`: Total votes are less than minimum required (10)

#### `update-voting-power`
```clarity
(define-public (update-voting-power (member principal) (new-power uint)))
```
Updates the voting power of a registered member. Only callable by contract owner.

**Parameters:**
- `member`: The principal address of the member
- `new-power`: The new voting power value

**Returns:** Response with success boolean

**Errors:**
- `err-owner-only (u100)`: Caller is not the contract owner
- `err-not-found (u101)`: Member is not registered

## Deployment Guide

### Local Development with Clarinet

1. Start the Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL environment.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments apply --testnet
```

3. Verify the deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Configure your mainnet settings in `settings/Mainnet.toml`

2. Review and test thoroughly on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

4. Save the contract address and transaction ID for reference

### Manual Deployment with Stacks CLI

Alternatively, deploy using the Stacks CLI:

```bash
stacks-cli deploy contracts/CityDAO.clar \
  --network testnet \
  --privateKey <your-private-key>
```

## Security Notes

### Security Features

- **Access Control**: Owner-only functions are protected with principal verification
- **Vote Integrity**: Double voting prevention through vote tracking map
- **Time Constraints**: Automatic enforcement of voting periods using block height
- **State Validation**: Comprehensive assertion checks before state modifications
- **Immutable Records**: Vote records and proposal history are permanently stored on-chain

### Security Considerations

1. **Voting Power Management**: The contract owner has the ability to update member voting power. This is a centralized aspect that should be used responsibly or migrated to a decentralized governance model.

2. **Minimum Vote Requirement**: The 10-vote minimum requirement may need adjustment based on community size to prevent governance attacks.

3. **Proposal Execution**: Anyone can execute a proposal after the voting period. While this is democratic, ensure monitoring systems are in place.

4. **Member Registration**: Currently, anyone can register as a member. Consider implementing additional verification mechanisms for production use.

5. **No Vote Withdrawal**: Once cast, votes cannot be changed. Ensure members understand this before voting.

### Recommended Security Practices

- Conduct thorough testing on testnet before mainnet deployment
- Implement a monitoring system for proposal creation and voting activity
- Consider implementing a proposal deposit system to prevent spam
- Regularly audit voting power distributions
- Establish a clear governance process for contract upgrades
- Consider implementing time-locks for sensitive owner functions
- Document and communicate the contract owner's responsibilities to the community

### Audit Status

This contract has not undergone a formal security audit. A professional audit is recommended before handling significant value or making critical governance decisions.

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation restricted to contract owner |
| u101 | err-not-found | Proposal or member not found |
| u102 | err-already-voted | Voter has already cast a vote on this proposal |
| u103 | err-voting-closed | Voting period has ended |
| u104 | err-unauthorized | Caller is not a registered member |
| u105 | err-proposal-active | Proposal is still active or already executed |
| u106 | err-insufficient-votes | Proposal did not meet minimum vote threshold |

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with a clear description

## License

This project is released under the MIT License. See the LICENSE file for details.

## Support

For questions, issues, or feature requests, please open an issue on the project repository.

## Roadmap

Future enhancements under consideration:

- Proposal categories with specific voting rules
- Delegated voting system
- Proposal funding and treasury management
- Multi-signature execution for approved proposals
- Reputation-based voting power
- Integration with city data oracles
- Mobile-friendly voting interface
- Quadratic voting mechanisms
- Proposal amendment system

## Acknowledgments

Built with Clarity on the Stacks blockchain for transparent and decentralized urban governance.
