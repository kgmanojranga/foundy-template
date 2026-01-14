# Foundry Starter Template

A professional, production-ready starter template for Ethereum smart contract development using Foundry. This template provides a complete development environment with comprehensive documentation, testing patterns, and deployment scripts.

## Features

- **Modern Solidity Development**: Uses Solidity 0.8.20 with best practices
- **Comprehensive Testing**: Unit tests, fuzz testing, invariant testing, and test inheritance patterns
- **Type-Safe Deployments**: Solidity-based deployment scripts with JSON caching
- **Complete Documentation**: Detailed guides for setup, testing, and deployment
- **Production Ready**: Configured for multiple networks with verification support
- **Developer Experience**: Pre-configured formatting, gas reporting, and coverage tools

## Quick Start

Get up and running in under 2 minutes:

```bash
# 1. Install Foundry (if not already installed)
curl -L https://foundry.paradigm.xyz | bash
foundryup

# 2. Clone and setup
git clone <your-repo-url>
cd foundry-starter
forge install

# 3. Build and test
forge build
forge test

# 4. Run tests with gas reporting
forge test --gas-report
```

## Project Structure

```
.
├── src/                          # Smart contracts
│   └── SimpleToken.sol          # Example ERC20 token implementation
├── test/                         # Test files
│   ├── BaseTest.sol             # Base test contract with common utilities
│   └── SimpleToken.t.sol        # Comprehensive test suite with fuzz tests
├── script/                       # Deployment scripts
│   └── Deploy.s.sol             # Main deployment script with JSON caching
├── docs/                         # Documentation
│   ├── ENVIRONMENT_SETUP.md     # Complete setup guide for all platforms
│   ├── COMMANDS.md              # Foundry commands reference
│   ├── TESTING_GUIDE.md         # Testing patterns and best practices
│   └── DEPLOYMENT_GUIDE.md      # Deployment workflows and strategies
├── lib/                          # Dependencies (managed by forge)
├── foundry.toml                  # Foundry configuration
├── .env.example                  # Environment variables template
├── .gitignore                   # Git ignore rules
└── README.md                     # This file
```

## Technology Stack

- **Foundry**: Fast, portable, and modular toolkit for Ethereum development
  - **Forge**: Ethereum testing framework
  - **Cast**: Command-line tool for interacting with contracts
  - **Anvil**: Local Ethereum node for testing
  - **Chisel**: Solidity REPL for quick testing
- **Solidity**: 0.8.20
- **forge-std**: Standard library for Foundry testing

## Documentation

Comprehensive guides are available in the `docs/` directory:

### Getting Started
- **[Environment Setup](docs/ENVIRONMENT_SETUP.md)**: Complete installation guide for Linux, macOS, and Windows/WSL
  - Installing Foundry
  - Editor configuration (VSCode, Vim, Emacs)
  - Project setup and dependencies
  - Troubleshooting common issues

### Development
- **[Commands Reference](docs/COMMANDS.md)**: Essential Foundry commands with examples
  - Forge commands (build, test, coverage)
  - Cast commands (blockchain interaction)
  - Anvil commands (local node)
  - Common workflows

- **[Testing Guide](docs/TESTING_GUIDE.md)**: Testing patterns and best practices
  - Writing unit tests
  - Fuzz testing examples
  - Invariant testing
  - Using cheatcodes (vm.prank, vm.warp, etc.)
  - BaseTest inheritance pattern
  - Gas optimization and coverage

### Deployment
- **[Deployment Guide](docs/DEPLOYMENT_GUIDE.md)**: Complete deployment workflows
  - Local deployment (Anvil)
  - Testnet deployment (Sepolia, Goerli, etc.)
  - Mainnet deployment strategies
  - Contract verification on Etherscan
  - Multi-chain deployment
  - Advanced patterns (CREATE2, upgrades)

## Example Contract

The template includes a complete ERC20 token implementation (`SimpleToken.sol`) demonstrating:

- Custom errors for gas efficiency
- Events for transparency
- Access control patterns
- Minting and burning functionality
- Comprehensive NatSpec documentation

## Testing Examples

The test suite (`test/SimpleToken.t.sol`) demonstrates:

### Unit Tests
```solidity
function test_Transfer() public {
    uint256 amount = 1000 * 10**TOKEN_DECIMALS;
    token.transfer(alice, amount);
    assertEq(token.balanceOf(alice), amount);
}
```

### Fuzz Tests
```solidity
function testFuzz_Transfer(address to, uint256 amount) public {
    vm.assume(to != address(0));
    vm.assume(amount <= token.balanceOf(deployer));
    token.transfer(to, amount);
    // Assertions...
}
```

### Cheatcodes
```solidity
function test_WithPrank() public {
    vm.prank(alice);
    token.transfer(bob, 100);
}

function test_WithTimeWarp() public {
    vm.warp(block.timestamp + 1 days);
    // Test time-dependent logic
}
```

### Test Organization
- BaseTest pattern for inheritance
- Organized test sections with comments
- Event testing with `vm.expectEmit`
- Revert testing with `vm.expectRevert`
- Complex multi-step scenarios

## Running Tests

```bash
# Run all tests
forge test

# Run with verbosity (shows more details)
forge test -vvv

# Run specific test contract
forge test --match-contract SimpleTokenTest

# Run specific test function
forge test --match-test test_Transfer

# Run with gas report
forge test --gas-report

# Run with coverage
forge coverage

# Run fuzz tests with custom runs
forge test --fuzz-runs 10000
```

## Deployment

### Local Deployment

```bash
# Terminal 1: Start local node
anvil

# Terminal 2: Deploy
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Testnet Deployment

```bash
# 1. Set up environment variables
cp .env.example .env
# Edit .env with your private key and RPC URLs

# 2. Deploy to Sepolia testnet
source .env
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

### Mainnet Deployment

```bash
# IMPORTANT: Test thoroughly on testnet first!
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --broadcast \
  --verify \
  --slow \
  -vvvv
```

See the [Deployment Guide](docs/DEPLOYMENT_GUIDE.md) for detailed instructions.

## Configuration

### Foundry Configuration

The `foundry.toml` file includes:

- Solidity version and optimizer settings
- RPC endpoint configurations
- Etherscan API key setup for verification
- Multiple profiles (default, ci, local, intense)
- Fuzz testing configuration

### Environment Variables

Copy `.env.example` to `.env` and configure:

```bash
# Private Keys (NEVER commit actual private keys!)
PRIVATE_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80

# RPC URLs
MAINNET_RPC_URL=https://eth-mainnet.g.alchemy.com/v2/YOUR_API_KEY
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY

# Block Explorer API Keys
ETHERSCAN_API_KEY=your_etherscan_api_key_here
```

## Additional Commands

### Code Formatting

```bash
# Format all Solidity files
forge fmt

# Check formatting without modifying
forge fmt --check
```

### Gas Snapshots

```bash
# Create gas snapshot
forge snapshot

# Compare with previous snapshot
forge snapshot --diff
```

### Contract Verification

```bash
# Verify on Etherscan
forge verify-contract <CONTRACT_ADDRESS> \
  src/SimpleToken.sol:SimpleToken \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

### Interact with Contracts

```bash
# Call read-only functions
cast call <CONTRACT_ADDRESS> "balanceOf(address)(uint256)" <ADDRESS> --rpc-url $RPC_URL

# Send transactions
cast send <CONTRACT_ADDRESS> "transfer(address,uint256)" <TO> 1000 \
  --private-key $PRIVATE_KEY \
  --rpc-url $RPC_URL
```

## Why Foundry?

### Coming from Hardhat?

Foundry offers several advantages:

- **Speed**: 10-100x faster test execution
- **Solidity Tests**: Write tests in Solidity, not JavaScript
- **Built-in Fuzzing**: Property-based testing out of the box
- **No Dependencies**: Single binary, no npm packages
- **Gas Reporting**: Built-in gas usage tracking
- **Anvil**: Faster than Hardhat Network

### Migration from Hardhat

1. Tests written in Solidity are more type-safe
2. No context switching between languages
3. Deployment scripts in Solidity can be tested
4. Faster CI/CD pipelines
5. Better gas reporting and optimization tools

## Best Practices

### Testing
- Use the BaseTest pattern for common setup
- Write one assertion per test when possible
- Use fuzz tests to find edge cases
- Test events and reverts explicitly
- Aim for high coverage, but focus on meaningful tests

### Development
- Run `forge fmt` before committing
- Use `forge snapshot` to track gas usage
- Keep deployment scripts simple and testable
- Use environment variables for sensitive data
- Never commit private keys or API keys

### Security
- Run tests with `forge test` before deployment
- Use `forge coverage` to find untested code
- Consider formal verification for critical contracts
- Get audits for production code
- Use hardware wallets for mainnet deployments

## CI/CD Integration

### GitHub Actions Example

```yaml
name: Tests

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
        with:
          submodules: recursive

      - name: Install Foundry
        uses: foundry-rs/foundry-toolchain@v1

      - name: Run tests
        run: forge test -vvv

      - name: Run coverage
        run: forge coverage
```

## Troubleshooting

### Build Failures

```bash
# Clean and rebuild
forge clean
forge build
```

### Test Failures

```bash
# Run with maximum verbosity
forge test -vvvvv

# Run specific failing test
forge test --match-test test_FailingTest -vvvv
```

### Dependency Issues

```bash
# Reinstall dependencies
rm -rf lib/
forge install
```

For more help, see [Environment Setup](docs/ENVIRONMENT_SETUP.md) or visit the [Foundry Book](https://book.getfoundry.sh/).

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass: `forge test`
5. Format code: `forge fmt`
6. Submit a pull request

## Resources

### Official Documentation
- [Foundry Book](https://book.getfoundry.sh/) - Complete Foundry documentation
- [Foundry GitHub](https://github.com/foundry-rs/foundry) - Source code and issues
- [forge-std](https://github.com/foundry-rs/forge-std) - Standard library documentation

### Community
- [Foundry Telegram](https://t.me/foundry_rs)
- [Ethereum StackExchange](https://ethereum.stackexchange.com/)
- [Awesome Foundry](https://github.com/crisgarner/awesome-foundry)

### Learning Resources
- [Foundry Tutorial](https://book.getfoundry.sh/tutorials/solidity-scripting)
- [Solidity by Example](https://solidity-by-example.org/)
- [Smart Contract Programmer](https://www.youtube.com/@smartcontractprogrammer)

## License

This project is licensed under the MIT License.

---

## Support

If you find this template helpful, please:
- Star the repository
- Share it with other developers
- Contribute improvements
- Report issues

For questions or issues:
- Open a GitHub issue
- Check the [documentation](docs/)
- Join the Foundry community

## Acknowledgments

- [Foundry Team](https://github.com/foundry-rs) for creating an amazing toolkit
- [OpenZeppelin](https://www.openzeppelin.com/) for smart contract standards
- The Ethereum developer community

---

**Happy Building!** 🛠️
