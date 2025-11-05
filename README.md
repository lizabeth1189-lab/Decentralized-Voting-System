# 🗳️ Decentralized Voting System

A trustless, transparent voting platform built on Stacks blockchain using Clarity smart contracts. Create polls, cast votes, and track results—all on-chain.

## ✨ Features

- **📊 Create Polls**: Set up polls with 2-4 voting options and custom durations
- **🔒 Secure Voting**: One vote per address per poll with on-chain verification
- **⏰ Time-Based Control**: Polls automatically activate and expire at specified block heights
- **📈 Real-Time Results**: Query vote counts and poll statistics anytime
- **👤 Voter History**: Track all polls a user has participated in
- **🛡️ Creator Controls**: Poll creators can end or cancel their polls

## 🏗️ Contract Structure

### Data Maps

- **polls**: Stores poll metadata (title, description, timing, vote counts)
- **poll-options**: Tracks individual voting options and their vote counts
- **votes**: Records each vote with voter address and chosen option
- **voter-history**: Maintains voting history per user
- **voter-poll-count**: Counts total polls each user has voted in

### Public Functions

#### `create-poll`
```clarity
(create-poll 
  (title (string-ascii 100))
  (description (string-ascii 500))
  (duration uint)
  (option1 (string-ascii 200))
  (option2 (string-ascii 200))
  (option3 (optional (string-ascii 200)))
  (option4 (optional (string-ascii 200)))
)
```
Creates a new poll with 2-4 options. Returns poll ID.

#### `cast-vote`
```clarity
(cast-vote (poll-id uint) (option-id uint))
```
Cast a vote for a specific option. Validates poll status and prevents double voting.

#### `end-poll`
```clarity
(end-poll (poll-id uint))
```
Allows poll creator to end their poll after the end-block is reached.

#### `cancel-poll`
```clarity
(cancel-poll (poll-id uint))
```
Allows poll creator to cancel their poll at any time.

### Read-Only Functions

- **`get-poll`**: Retrieve poll details
- **`get-poll-option`**: Get option description and vote count
- **`get-vote`**: Check how a specific address voted
- **`has-voted`**: Check if address has voted in a poll
- **`is-poll-active`**: Verify if poll is currently accepting votes
- **`get-poll-results`**: Get complete poll results and status
- **`get-voter-poll-count`**: Get total polls a voter has participated in
- **`get-current-block`**: Get current Stacks block height

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed

### Installation

```bash
git clone <repository-url>
cd Decentralized-Voting-System
clarinet check
```

### Testing

```bash
clarinet test
```

### Deployment

```bash
clarinet deploy
```

## 📝 Usage Examples

### Create a Poll

```clarity
(contract-call? .Decentralized-Voting-System create-poll
  "Favorite Color"
  "Vote for your favorite color"
  u144  ;; duration in blocks (~24 hours)
  "Red"
  "Blue"
  (some "Green")
  (some "Yellow")
)
```

### Cast a Vote

```clarity
(contract-call? .Decentralized-Voting-System cast-vote
  u0  ;; poll-id
  u1  ;; option-id
)
```

### Check Results

```clarity
(contract-call? .Decentralized-Voting-System get-poll-results u0)
```

### Query Vote Count for Option

```clarity
(contract-call? .Decentralized-Voting-System get-poll-option u0 u1)
```

## 🔐 Error Codes

- `u100`: Owner-only operation
- `u101`: Poll not found
- `u102`: Poll has ended
- `u103`: Poll has not started
- `u104`: Already voted in this poll
- `u105`: Invalid option ID
- `u106`: Poll still active (cannot end yet)
- `u107`: Unauthorized operation

## 🎯 Use Cases

- 🏛️ **DAO Governance**: Community decision-making
- 🎓 **Academic**: Student council elections
- 🏢 **Corporate**: Shareholder voting
- 🌍 **Community**: Local decision-making
- 🎮 **Gaming**: In-game choices and events

## 🧪 Testing Scenarios

1. Create polls with varying option counts
2. Vote in active polls
3. Attempt double voting (should fail)
4. Vote before/after poll window (should fail)
5. Check voter history and poll results
6. End polls as creator after end-block
7. Cancel active polls as creator

## 🛠️ Development

The contract uses Clarity 2.0 syntax with `stacks-block-height` for time management. All string inputs use `string-ascii` for efficient storage.

## 📄 License

MIT

## 🤝 Contributing

Contributions welcome! Please open an issue or submit a PR.

---

Built with ❤️ on Stacks blockchain

