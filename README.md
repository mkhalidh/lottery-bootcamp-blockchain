# Lottery Bootcamp Blockchain

A Foundry-based Solidity lottery collection containing an ETH raffle, a sponsor-funded USDC raffle, and an early Chainlink VRF learning implementation. The complete versions use Chainlink Automation to trigger draws and Chainlink VRF to select winners with verifiable randomness.

## Run the Project Locally

### Prerequisites

- [Git](https://git-scm.com/)
- [Foundry](https://getfoundry.sh/) (`forge`, `anvil`, and `cast`)
- Make (optional, for the included convenience commands)

### 1. Clone the repository with dependencies

```bash
git clone --recurse-submodules https://github.com/mkhalidh/lottery-bootcamp-blockchain.git
cd lottery-bootcamp-blockchain
```

If the repository was cloned without `--recurse-submodules`, run:

```bash
git submodule update --init --recursive
```

### 2. Build and test the ETH raffle

```bash
cd foundry-smart-contract-lottery-cu
forge build
forge test -vv
```

### 3. Build and test the USDC raffle

```bash
cd ../usdc/foundry-smart-contract-lottery-cu
forge build
forge test -vv
```

### 4. Run the early learning version

```bash
cd ../../lottery-foundry
forge build
```

`lottery-foundry` is an earlier learning draft. The two complete implementations contain deployment scripts and full test suites.

## Project Overview

This repository shows the progression from a basic VRF raffle to two complete automated lottery implementations:

| Project | Entry and prize model | Status |
| --- | --- | --- |
| `foundry-smart-contract-lottery-cu` | Players pay ETH; the winner receives the contract's ETH balance | Complete implementation with scripts and tests |
| `usdc/foundry-smart-contract-lottery-cu` | Players enter without paying USDC; the sponsor contributes 1 USDC per accepted entry | Complete custom implementation with scripts, mocks, and tests |
| `lottery-foundry` | Basic ETH raffle using Chainlink VRF v2 | Early learning draft |

## Technologies Used

| Technology | Purpose |
| --- | --- |
| Solidity | Smart contract development |
| Foundry / Forge | Compilation, testing, scripting, and deployment |
| Anvil | Local Ethereum development node |
| Chainlink VRF v2 and v2.5 | Verifiable random winner selection |
| Chainlink Automation | Time-based raffle upkeep and draw triggering |
| USDC / IERC20 / SafeERC20 | Stablecoin prize handling in the sponsored raffle |
| Forge Standard Library | Solidity testing and scripting utilities |
| Make | Short commands for build, test, local node, and deployment workflows |

## Lottery Architecture

```mermaid
flowchart TD
    A[Player enters raffle] --> B[Raffle stores player]
    B --> C{Draw conditions met?}
    C -- No --> B
    C -- Yes --> D[Chainlink Automation calls performUpkeep]
    D --> E[Raffle requests Chainlink VRF randomness]
    E --> F[VRF Coordinator returns random word]
    F --> G[Raffle calculates winner index]
    G --> H[Winner receives ETH or USDC prize]
    H --> I[Raffle resets and reopens]
```

### USDC sponsorship flow

```mermaid
flowchart LR
    S[Sponsor wallet] -->|Approves limited USDC allowance| U[USDC token]
    P[Unique player] -->|Calls enterRaffle| R[USDC Raffle]
    R -->|transferFrom sponsor: 1 USDC| U
    U -->|Funds current pot| R
    R -->|VRF-selected prize| W[Winner]
```

## How the Complete Raffles Work

### ETH raffle

1. A player calls `enterRaffle()` and sends at least the configured entrance fee.
2. The contract records the player and emits `RaffleEnter`.
3. `checkUpkeep()` confirms that the interval passed, the raffle is open, and funds and players exist.
4. Chainlink Automation calls `performUpkeep()`.
5. The contract changes to `CALCULATING` and requests randomness from Chainlink VRF v2.5.
6. `fulfillRandomWords()` selects a winner, clears the player list, reopens the raffle, and transfers the full ETH balance.

### Sponsor-funded USDC raffle

1. The sponsor approves the raffle to spend a limited amount of USDC.
2. A unique wallet calls `enterRaffle()` and pays only network gas.
3. The contract pulls 1 USDC from the sponsor and issues a logical ticket through an event.
4. A maximum of five unique wallets can enter one lottery round.
5. Automation and VRF trigger and settle the draw.
6. The selected wallet receives the actual USDC pot, the lottery ID increments, and the next round opens automatically.

## Codebase Guide

### Repository structure

```text
lottery-bootcamp-blockchain/
|-- foundry-smart-contract-lottery-cu/     # Complete ETH raffle
|   |-- src/Raffle.sol                     # Main ETH raffle contract
|   |-- script/                            # Deployment and VRF setup scripts
|   |-- test/unit/                         # Unit tests
|   |-- test/staging/                      # Live-network staging test
|   |-- test/mocks/                        # Local LINK token mock
|   `-- foundry.toml                       # Foundry and RPC configuration
|-- lottery-foundry/                       # Early VRF v2 learning draft
|   |-- src/Raffle.sol                     # Basic raffle contract
|   `-- foundry.toml                       # Foundry configuration
`-- usdc/foundry-smart-contract-lottery-cu/ # Complete USDC raffle
    |-- src/Raffle.sol                     # Sponsor-funded raffle contract
    |-- script/                            # Deploy, VRF, and USDC approval scripts
    |-- test/unit/                         # USDC raffle unit tests
    |-- test/mocks/                        # USDC and VRF mocks
    `-- foundry.toml                       # Foundry and RPC configuration
```

### Important files

| File | Responsibility |
| --- | --- |
| `foundry-smart-contract-lottery-cu/src/Raffle.sol` | Accepts ETH entries, requests VRF randomness, selects a winner, and transfers the ETH pot |
| `foundry-smart-contract-lottery-cu/script/DeployRaffle.s.sol` | Loads network configuration, deploys the raffle, and registers it as a VRF consumer |
| `foundry-smart-contract-lottery-cu/script/HelperConfig.s.sol` | Provides Mainnet, Sepolia, and local Anvil configuration |
| `foundry-smart-contract-lottery-cu/script/Interactions.s.sol` | Creates, funds, and manages Chainlink VRF subscriptions and consumers |
| `foundry-smart-contract-lottery-cu/test/unit/RaffleTest.t.sol` | Tests entry rules, upkeep, VRF fulfillment, payout, and raffle reset behavior |
| `usdc/foundry-smart-contract-lottery-cu/src/Raffle.sol` | Enforces unique entries, pulls sponsor-funded USDC, tracks ticket and lottery IDs, and pays the winner |
| `usdc/foundry-smart-contract-lottery-cu/script/Interactions.s.sol` | Includes VRF subscription helpers plus the capped USDC approval script |
| `usdc/foundry-smart-contract-lottery-cu/test/unit/RaffleTest.t.sol` | Tests sponsor allowance, duplicate prevention, player cap, upkeep, VRF settlement, and exact USDC payout |
| `lottery-foundry/src/Raffle.sol` | Demonstrates the earlier Chainlink VRF v2 raffle approach |

## Common Commands

Run these commands inside either complete project directory:

| Command | Description |
| --- | --- |
| `forge build` | Compile contracts |
| `forge test -vv` | Run tests with logs |
| `forge coverage` | Generate a test coverage report |
| `forge fmt --check` | Check Solidity formatting |
| `forge snapshot` | Record gas usage snapshots |
| `anvil` or `make anvil` | Start a local Ethereum node |
| `make deploy` | Deploy to the local Anvil network |

## Environment Configuration

Environment files are intentionally not committed. For Sepolia deployment, copy the relevant example file and fill it locally:

```bash
cp .env.example .env
```

PowerShell equivalent:

```powershell
Copy-Item .env.example .env
```

The USDC version uses:

```dotenv
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
PRIVATE_KEY=0xYOUR_TEST_WALLET_PRIVATE_KEY
SPONSOR_ADDRESS=0xYOUR_ADMIN_WALLET_ADDRESS
VRF_SUBSCRIPTION_ID=YOUR_FUNDED_VRF_SUBSCRIPTION_ID
RAFFLE_ADDRESS=0xDEPLOYED_RAFFLE_ADDRESS
ETHERSCAN_API_KEY=YOUR_ETHERSCAN_API_KEY
```

Never commit `.env` or use a wallet containing valuable mainnet assets.

## Local Deployment

Inside a complete project directory:

```bash
anvil
```

In another terminal:

```bash
make deploy
```

For the USDC raffle, approve the contract after deployment:

```bash
make approveUsdc
```

## Sepolia Deployment

1. Create and fund a Chainlink VRF v2.5 subscription.
2. Add the required values to the local `.env` file.
3. Deploy the selected raffle:

```bash
make deploy ARGS="--network sepolia"
```

4. For the USDC version, set `RAFFLE_ADDRESS` and approve the capped allowance:

```bash
make approveUsdc ARGS="--network sepolia"
```

5. Register the deployed raffle as a Chainlink Automation custom-logic upkeep.

Detailed project-specific instructions are available in each complete project's `DEPLOYMENT_GUIDE.md`.

## Testing Coverage

The complete suites cover:

- Initialization and raffle state transitions
- Minimum ETH entrance fee validation
- Player and event recording
- Chainlink Automation conditions
- VRF request and fulfillment restrictions
- Winner selection, payout, and state reset
- USDC sponsor balance and allowance failures
- Duplicate USDC entries and the five-player cap
- Sequential ticket and lottery IDs
- Exact USDC prize calculation

## Security Notes

- Randomness is requested from Chainlink VRF instead of block variables.
- Entries are blocked while a winner is being calculated.
- The USDC implementation uses `SafeERC20` and a capped allowance workflow.
- State is reset before the external prize transfer.
- Secrets and private keys belong only in ignored local environment files.
- These educational contracts have not been professionally audited; use a testnet first.

## License

The Solidity source files use the MIT SPDX license identifier. Third-party dependencies keep their own licenses.
