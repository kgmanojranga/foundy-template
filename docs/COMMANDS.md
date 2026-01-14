# Foundry Commands Reference

A comprehensive guide to the most important Foundry commands for smart contract development.

## Table of Contents

- [Forge Commands](#forge-commands)
- [Cast Commands](#cast-commands)
- [Anvil Commands](#anvil-commands)
- [Chisel Commands](#chisel-commands)
- [Common Workflows](#common-workflows)

## Forge Commands

Forge is the Foundry testing framework and build tool.

### Building Contracts

```bash
# Compile all contracts
forge build

# Compile with specific Solidity version
forge build --use 0.8.20

# Force recompilation (ignore cache)
forge build --force

# Build and show sizes
forge build --sizes

# Watch for changes and rebuild
forge build --watch
```

### Testing

#### Basic Testing

```bash
# Run all tests
forge test

# Run tests with verbose output
forge test -v         # Show stack traces for failing tests
forge test -vv        # Show stack traces for all tests
forge test -vvv       # Show stack traces and setup
forge test -vvvv      # Show stack traces, setup, and all logs
forge test -vvvvv     # Show stack traces, setup, logs, and storage changes

# Run tests in parallel (default)
forge test --threads 4

# Run tests sequentially
forge test --no-parallel
```

#### Selective Testing

```bash
# Run specific test contract
forge test --match-contract SimpleTokenTest

# Run specific test function
forge test --match-test test_Transfer

# Run tests matching a pattern
forge test --match-test "test_Revert*"

# Run tests NOT matching a pattern
forge test --no-match-test "testFuzz*"

# Run tests in specific file
forge test --match-path test/SimpleToken.t.sol

# Combine multiple filters
forge test --match-contract SimpleTokenTest --match-test "test_Mint*" -vvv
```

#### Gas Reporting

```bash
# Show gas report for all functions
forge test --gas-report

# Save gas report to file
forge test --gas-report > gas-report.txt

# Show gas snapshot comparison
forge snapshot
forge snapshot --diff
```

#### Fuzz Testing

```bash
# Run with custom number of fuzz runs
forge test --fuzz-runs 10000

# Set fuzz seed for reproducibility
forge test --fuzz-seed 42

# Run with specific fuzz profile
forge test --fuzz-runs 50000 --match-test "testFuzz*"
```

#### Coverage

```bash
# Generate coverage report
forge coverage

# Generate detailed coverage report
forge coverage --report lcov
forge coverage --report summary

# Generate HTML coverage report (requires lcov)
forge coverage --report lcov
genhtml lcov.info -o coverage/

# View coverage for specific contracts
forge coverage --match-contract SimpleToken
```

### Debugging

```bash
# Debug a specific test
forge debug test/SimpleToken.t.sol --sig "test_Transfer()"

# Run debugger in TUI mode
forge test --debug "test_Transfer" -vvvvv
```

### Dependencies

```bash
# Install a dependency from GitHub
forge install OpenZeppelin/openzeppelin-contracts

# Install specific version
forge install OpenZeppelin/openzeppelin-contracts@v4.9.0

# Install and create remapping
forge install OpenZeppelin/openzeppelin-contracts --no-commit

# Update all dependencies
forge update

# Update specific dependency
forge update lib/forge-std

# Remove a dependency
forge remove openzeppelin-contracts

# List installed dependencies
forge list
```

### Code Formatting

```bash
# Format all Solidity files
forge fmt

# Check formatting without changing files
forge fmt --check

# Format specific file
forge fmt src/SimpleToken.sol
```

### Snapshots

```bash
# Create gas snapshot
forge snapshot

# Compare with previous snapshot
forge snapshot --diff

# Create snapshot for specific tests
forge snapshot --match-contract SimpleTokenTest

# Snapshot with custom output file
forge snapshot --snap gas-snapshot.txt
```

### Contract Verification

```bash
# Verify contract on Etherscan
forge verify-contract <CONTRACT_ADDRESS> src/SimpleToken.sol:SimpleToken \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Verify with constructor arguments
forge verify-contract <CONTRACT_ADDRESS> src/SimpleToken.sol:SimpleToken \
  --constructor-args $(cast abi-encode "constructor(string,string,uint8)" "Simple Token" "SMPL" 18) \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Check verification status
forge verify-check <GUID> --chain sepolia
```

### Utilities

```bash
# Flatten a contract (combine all imports)
forge flatten src/SimpleToken.sol

# Get contract function signatures
forge inspect SimpleToken methods

# Get contract storage layout
forge inspect SimpleToken storage-layout

# Get contract ABI
forge inspect SimpleToken abi

# Generate Solidity bindings
forge bind
```

## Cast Commands

Cast is a command-line tool for interacting with Ethereum.

### Blockchain Queries

```bash
# Get block number
cast block-number --rpc-url $SEPOLIA_RPC_URL

# Get block information
cast block latest --rpc-url $SEPOLIA_RPC_URL
cast block 12345 --rpc-url $SEPOLIA_RPC_URL

# Get transaction information
cast tx <TX_HASH> --rpc-url $SEPOLIA_RPC_URL

# Get transaction receipt
cast receipt <TX_HASH> --rpc-url $SEPOLIA_RPC_URL

# Get account balance
cast balance <ADDRESS> --rpc-url $SEPOLIA_RPC_URL

# Get account nonce
cast nonce <ADDRESS> --rpc-url $SEPOLIA_RPC_URL

# Get contract code
cast code <CONTRACT_ADDRESS> --rpc-url $SEPOLIA_RPC_URL
```

### Contract Interactions

```bash
# Call a read-only function
cast call <CONTRACT_ADDRESS> "balanceOf(address)(uint256)" <ADDRESS> --rpc-url $SEPOLIA_RPC_URL

# Send a transaction (write operation)
cast send <CONTRACT_ADDRESS> "transfer(address,uint256)" <TO_ADDRESS> 1000 \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL

# Send with gas parameters
cast send <CONTRACT_ADDRESS> "mint(address,uint256)" <TO_ADDRESS> 1000 \
  --gas-limit 100000 \
  --gas-price 20gwei \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL

# Estimate gas for a transaction
cast estimate <CONTRACT_ADDRESS> "transfer(address,uint256)" <TO_ADDRESS> 1000 \
  --from <FROM_ADDRESS> \
  --rpc-url $SEPOLIA_RPC_URL
```

### ABI Encoding/Decoding

```bash
# Encode function call
cast calldata "transfer(address,uint256)" 0x... 1000

# Encode constructor arguments
cast abi-encode "constructor(string,string,uint8)" "Simple Token" "SMPL" 18

# Decode function output
cast abi-decode "balanceOf(address)(uint256)" <OUTPUT_DATA>

# Get function selector (4-byte signature)
cast sig "transfer(address,uint256)"

# Get event topic hash
cast keccak "Transfer(address,address,uint256)"
```

### Address Utilities

```bash
# Convert address to checksum format
cast to-checksum-address 0xabc...

# Get address from private key
cast wallet address --private-key $PRIVATE_KEY

# Get address from public key
cast wallet address --public-key <PUBLIC_KEY>

# Generate random address
cast wallet new

# Generate vanity address
cast wallet vanity --starts-with 0xdead
```

### Number Conversions

```bash
# Convert to hex
cast to-hex 255

# Convert from hex
cast to-dec 0xff

# Convert to Wei
cast to-wei 1 ether
cast to-wei 100 gwei

# Convert from Wei
cast from-wei 1000000000000000000
cast from-wei 1000000000000000000 ether

# Convert to UTF8
cast to-utf8 0x48656c6c6f

# Convert from UTF8
cast from-utf8 "Hello"
```

### ENS Resolution

```bash
# Resolve ENS name to address
cast resolve-name vitalik.eth --rpc-url $MAINNET_RPC_URL

# Reverse resolve address to ENS name
cast lookup-address 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045 --rpc-url $MAINNET_RPC_URL
```

### Sending ETH

```bash
# Send ETH to an address
cast send <TO_ADDRESS> --value 0.1ether --private-key $PRIVATE_KEY --rpc-url $SEPOLIA_RPC_URL

# Send with custom gas settings
cast send <TO_ADDRESS> --value 0.1ether \
  --gas-price 30gwei \
  --gas-limit 21000 \
  --private-key $PRIVATE_KEY \
  --rpc-url $SEPOLIA_RPC_URL
```

### Storage Inspection

```bash
# Read storage slot
cast storage <CONTRACT_ADDRESS> <SLOT> --rpc-url $SEPOLIA_RPC_URL

# Find storage slot for a variable
forge inspect SimpleToken storage-layout
```

## Anvil Commands

Anvil is a local Ethereum node for testing.

### Starting Anvil

```bash
# Start with default settings (10 accounts, 10000 ETH each)
anvil

# Start on custom port
anvil --port 8546

# Start with custom accounts
anvil --accounts 20 --balance 1000

# Start with specific chain ID
anvil --chain-id 31337

# Start with specific block time
anvil --block-time 2

# Fork from mainnet
anvil --fork-url $MAINNET_RPC_URL

# Fork from specific block
anvil --fork-url $MAINNET_RPC_URL --fork-block-number 18000000

# Start with custom mnemonic
anvil --mnemonic "test test test test test test test test test test test junk"

# Enable mining on demand (manual mode)
anvil --no-mining
```

### Anvil State Management

```bash
# Dump state to file
cast rpc anvil_dumpState > state.json --rpc-url http://localhost:8545

# Load state from file
cast rpc anvil_loadState "$(cat state.json)" --rpc-url http://localhost:8545

# Reset to fresh state
cast rpc anvil_reset --rpc-url http://localhost:8545

# Mine blocks manually
cast rpc anvil_mine --rpc-url http://localhost:8545
cast rpc anvil_mine 10 --rpc-url http://localhost:8545

# Set next block timestamp
cast rpc anvil_setNextBlockTimestamp 1700000000 --rpc-url http://localhost:8545

# Impersonate account
cast rpc anvil_impersonateAccount <ADDRESS> --rpc-url http://localhost:8545
cast rpc anvil_stopImpersonatingAccount <ADDRESS> --rpc-url http://localhost:8545
```

## Chisel Commands

Chisel is a Solidity REPL for quick testing and experimentation.

```bash
# Start Chisel
chisel

# Within Chisel REPL:
# ➜ uint256 x = 42;
# ➜ x * 2
# ➜ !help       (show help)
# ➜ !quit       (exit)
# ➜ !clear      (clear session)
# ➜ !source     (show session source)
# ➜ !fork <url> (fork from network)
```

## Common Workflows

### Complete Development Workflow

```bash
# 1. Install dependencies
forge install

# 2. Build contracts
forge build

# 3. Run tests
forge test

# 4. Check coverage
forge coverage

# 5. Format code
forge fmt

# 6. Create gas snapshot
forge snapshot
```

### Testing Workflow

```bash
# Quick test during development
forge test --match-contract MyContract -vvv

# Full test suite before commit
forge test && forge coverage && forge fmt --check

# CI/CD testing
forge test --gas-report && forge coverage
```

### Deployment Workflow

```bash
# 1. Start local node
anvil

# 2. Deploy locally (in another terminal)
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast

# 3. Test on testnet
forge script script/Deploy.s.sol --rpc-url $SEPOLIA_RPC_URL --broadcast --verify

# 4. Verify on Etherscan (if not done during deployment)
forge verify-contract <ADDRESS> src/SimpleToken.sol:SimpleToken --chain sepolia
```

### Debugging Workflow

```bash
# 1. Run test with maximum verbosity
forge test --match-test test_MyFunction -vvvvv

# 2. Use debugger if needed
forge debug test/MyTest.t.sol --sig "test_MyFunction()"

# 3. Check gas usage
forge test --match-test test_MyFunction --gas-report

# 4. Analyze storage layout
forge inspect MyContract storage-layout
```

### Forking Workflow

```bash
# 1. Start Anvil with fork
anvil --fork-url $MAINNET_RPC_URL --fork-block-number 18000000

# 2. In another terminal, interact with forked state
cast call <MAINNET_CONTRACT> "balanceOf(address)" <ADDRESS> --rpc-url http://localhost:8545

# 3. Run tests against fork
forge test --fork-url $MAINNET_RPC_URL --fork-block-number 18000000
```

## Environment Variables

Set these in your shell or `.env` file:

```bash
# RPC URLs
export MAINNET_RPC_URL="https://eth-mainnet.g.alchemy.com/v2/YOUR_KEY"
export SEPOLIA_RPC_URL="https://eth-sepolia.g.alchemy.com/v2/YOUR_KEY"

# Private key (NEVER commit this!)
export PRIVATE_KEY="0x..."

# Etherscan API key
export ETHERSCAN_API_KEY="your_key_here"
```

## Tips and Best Practices

1. **Use Aliases**: Create shell aliases for commonly used commands
   ```bash
   alias ft="forge test"
   alias ftv="forge test -vvv"
   alias fb="forge build"
   ```

2. **Use Profiles**: Define profiles in `foundry.toml` for different scenarios
   ```bash
   forge test --profile ci
   ```

3. **Save Gas Reports**: Track gas usage over time
   ```bash
   forge test --gas-report > gas-reports/$(date +%Y%m%d).txt
   ```

4. **Use Make**: Create a `Makefile` to automate common tasks
   ```makefile
   test:
       forge test -vvv

   coverage:
       forge coverage

   deploy-local:
       forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
   ```

## Additional Resources

- [Foundry Book - Forge Commands](https://book.getfoundry.sh/reference/forge/)
- [Foundry Book - Cast Commands](https://book.getfoundry.sh/reference/cast/)
- [Foundry Book - Anvil](https://book.getfoundry.sh/reference/anvil/)
- [Cheatcodes Reference](https://book.getfoundry.sh/cheatcodes/)