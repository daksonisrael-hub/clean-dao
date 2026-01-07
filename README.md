## 🎯 Project Overview

CleanDAO is a decentralized autonomous organization designed to crowdsource audit reports and combat corruption through transparent, incentivized reporting. The system enables users to submit corruption reports, validate them through community consensus, and earn rewards for successful audits.

## 🏗️ System Architecture

### Core Components

1. **Audit Report System**: Submit detailed corruption reports with stake requirements
2. **Community Validation**: Decentralized voting mechanism for report verification
3. **Reward Distribution**: Incentive system for successful reporters and validators
4. **Governance Tokens**: Earned through participation and used for system governance
5. **Reputation System**: Track user success rates and build community trust

## 📋 Features

### For Report Submitters
- Submit detailed audit reports with evidence hashes
- Stake STX tokens to demonstrate commitment
- Earn rewards for validated reports (20% bonus)
- Build reputation through successful reporting
- Receive governance tokens for participation

### For Validators
- Vote on report validity with stake requirements
- Earn governance tokens for validation work
- Build validator reputation and statistics
- Participate in community consensus building

### System Features
- Transparent voting periods (1 week)
- Minimum validation thresholds
- Anti-spam protection through staking
- Immutable evidence tracking
- DAO treasury management

## 🚀 Getting Started

### Prerequisites
- Clarinet CLI installed
- STX tokens for staking
- Basic understanding of Clarity smart contracts

### Installation & Setup

```bash
# Clone the project
git clone <repository-url>
cd clean-dao

# Install dependencies
npm install

# Check contract validity
clarinet check

# Run tests
npm test
```

## 📄 Smart Contract Functions

### Public Functions

#### `submit-audit-report`
Submit a new corruption audit report
```clarity
(submit-audit-report target-entity report-title report-content evidence-hash stake-amount)
```

#### `vote-on-report`
Vote to validate or reject an audit report
```clarity
(vote-on-report report-id vote validator-stake)
```

#### `finalize-report-validation`
Finalize the validation process after voting period
```clarity
(finalize-report-validation report-id)
```

#### `claim-report-reward`
Claim rewards for validated reports
```clarity
(claim-report-reward report-id)
```

#### `initialize-categories`
Initialize default report categories (owner only)
```clarity
(initialize-categories)
```

### Read-Only Functions

#### `get-audit-report`
Retrieve audit report details
```clarity
(get-audit-report report-id)
```

#### `get-user-profile`
Get user statistics and reputation
```clarity
(get-user-profile user-principal)
```

#### `get-validator-stats`
Get validator performance metrics
```clarity
(get-validator-stats validator-principal)
```

#### `get-contract-stats`
Get overall system statistics
```clarity
(get-contract-stats)
```

## 🎲 Usage Examples

### 1. Submit Audit Report
```clarity
;; Submit a financial fraud report with 1 STX stake
(contract-call? .clean-dao-audit submit-audit-report
  "XYZ Corporation"
  "Financial Misappropriation"
  "Evidence shows systematic fund diversion through shell companies. Detailed analysis attached."
  "sha256:abc123def456..."
  u1000000) ;; 1 STX in microSTX
```

### 2. Validate Report
```clarity
;; Vote to validate report #1 with 1 STX stake
(contract-call? .clean-dao-audit vote-on-report
  u1    ;; report-id
  true  ;; vote (true = valid, false = invalid)
  u1000000) ;; validator stake
```

### 3. Claim Rewards
```clarity
;; Claim rewards for validated report
(contract-call? .clean-dao-audit claim-report-reward u1)
```

## 🔧 Configuration

### System Parameters
- **MIN_STAKE_AMOUNT**: 1 STX (1,000,000 microSTX)
- **VOTING_PERIOD**: 1,008 blocks (~1 week)
- **VALIDATION_THRESHOLD**: 3 minimum votes required
- **REWARD_PERCENTAGE**: 20% bonus for validated reports

### Report Categories
1. **Financial Fraud** - Min stake: 1 STX
2. **Procurement Corruption** - Min stake: 2 STX  
3. **Regulatory Violations** - Min stake: 1 STX

## 🔐 Security Features

- Stake requirements prevent spam submissions
- Time-locked voting periods ensure deliberation
- Multi-validator consensus for report validation
- Immutable evidence hash storage
- Owner-only emergency functions

## 🏆 Incentive Structure

### For Reporters
- Governance tokens: 1 per 1,000 microSTX staked
- Bonus tokens: 100 for validated reports
- Reputation building through success rate
- 20% stake bonus for validated reports

### For Validators
- Governance tokens: 1 per 2,000 microSTX staked
- Reputation tracking through validation count
- Future governance participation rights

## 📊 Data Structures

### Audit Report
```clarity
{
  reporter: principal,
  target-entity: (string-ascii 256),
  report-title: (string-ascii 128),
  report-content: (string-ascii 1024),
  evidence-hash: (string-ascii 64),
  stake-amount: uint,
  block-height: uint,
  status: (string-ascii 20),
  validation-score: int,
  vote-count: uint,
  reward-claimed: bool
}
```

### User Profile
```clarity
{
  total-reports: uint,
  successful-reports: uint,
  total-stake: uint,
  reputation-score: uint,
  governance-tokens: uint,
  last-activity: uint
}
```

## 🚨 Error Codes

- `ERR_UNAUTHORIZED (u100)`: Unauthorized access
- `ERR_INVALID_REPORT (u101)`: Invalid report data
- `ERR_INSUFFICIENT_STAKE (u102)`: Stake below minimum
- `ERR_REPORT_NOT_FOUND (u103)`: Report doesn't exist
- `ERR_ALREADY_VOTED (u104)`: Already voted on report
- `ERR_VOTING_PERIOD_ENDED (u105)`: Voting period expired
- `ERR_INSUFFICIENT_FUNDS (u106)`: Insufficient funds
- `ERR_INVALID_AMOUNT (u107)`: Invalid amount
- `ERR_REPORT_NOT_VALIDATED (u108)`: Report not validated
- `ERR_UNAUTHORIZED_WITHDRAWAL (u109)`: Unauthorized withdrawal
- `ERR_INVALID_STATUS (u110)`: Invalid status

## 🧪 Testing

Run the test suite:
```bash
npm test
```

Test individual functions:
```bash
clarinet test tests/clean-dao-audit.test.ts
```

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Submit audit reports for testing
4. Run tests and ensure contracts pass `clarinet check`
5. Submit pull request with detailed description

## 📜 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🔗 Links

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)

## 📞 Support

For questions, issues, or contributions:
- Create an issue in the GitHub repository
- Join the community discussions
- Review the documentation and examples

---

**CleanDAO**: Fighting corruption through decentralized transparency and community-driven accountability.