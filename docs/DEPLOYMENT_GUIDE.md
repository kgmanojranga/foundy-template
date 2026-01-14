# Deployment Guide

A comprehensive guide to deploying smart contracts using Foundry's scripting system.

## Table of Contents

- [Deployment Scripts](#deployment-scripts)
- [Local Deployment](#local-deployment)
- [Testnet Deployment](#testnet-deployment)
- [Mainnet Deployment](#mainnet-deployment)
- [Contract Verification](#contract-verification)
- [Deployment Workflows](#deployment-workflows)
- [Advanced Patterns](#advanced-patterns)
- [Best Practices](#best-practices)

## Deployment Scripts

Foundry uses Solidity scripts for deployments, providing type safety and the ability to test deployment logic.

### Basic Deployment Script Structure

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {MyContract} from "../src/MyContract.sol";

contract DeployScript is Script {
    function run() external returns (MyContract) {
        // Load private key from environment
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy contract
        MyContract myContract = new MyContract();

        // Stop broadcasting
        vm.stopBroadcast();

        return myContract;
    }
}
```

### Script with Constructor Arguments

```solidity
contract DeployScript is Script {
    function run() external returns (SimpleToken) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        SimpleToken token = new SimpleToken(
            "Simple Token",
            "SMPL",
            18
        );

        vm.stopBroadcast();

        return token;
    }
}
```

## Local Deployment

### Step 1: Start Anvil

```bash
# Start local Ethereum node
anvil
```

Anvil will start with:
- 10 pre-funded accounts
- Each account has 10,000 ETH
- Chain ID: 31337
- RPC URL: http://localhost:8545

### Step 2: Deploy to Anvil

```bash
# Deploy using the first Anvil account
forge script script/Deploy.s.sol \
  --rpc-url http://localhost:8545 \
  --broadcast

# Or use the default Anvil private key explicitly
forge script script/Deploy.s.sol \
  --rpc-url anvil \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80 \
  --broadcast
```

### Step 3: Verify Deployment

```bash
# Get deployed contract address from the output
export CONTRACT_ADDRESS=<deployed_address>

# Interact with the contract using cast
cast call $CONTRACT_ADDRESS "name()(string)" --rpc-url http://localhost:8545
cast call $CONTRACT_ADDRESS "totalSupply()(uint256)" --rpc-url http://localhost:8545
```

## Testnet Deployment

### Prerequisites

1. **Get Testnet ETH**
   - Sepolia: https://sepoliafaucet.com/
   - Goerli: https://goerlifaucet.com/
   - Mumbai (Polygon): https://faucet.polygon.technology/

2. **Set Up Environment Variables**

```bash
# Copy example env file
cp .env.example .env

# Edit .env with your values
PRIVATE_KEY=your_private_key_here
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_API_KEY
ETHERSCAN_API_KEY=your_etherscan_api_key
```

### Deploy to Sepolia

```bash
# Load environment variables
source .env

# Deploy to Sepolia
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  -vvvv
```

### Deploy Without Verification (Verify Later)

```bash
# Deploy first
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  -vvvv

# Verify later
forge verify-contract <CONTRACT_ADDRESS> \
  src/SimpleToken.sol:SimpleToken \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

### Deploy with Constructor Arguments

```bash
# For contracts with constructor arguments
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --constructor-args $(cast abi-encode "constructor(string,string,uint8)" "My Token" "MTK" 18) \
  -vvvv
```

## Mainnet Deployment

### Safety Checklist

Before deploying to mainnet:

- [ ] All tests pass: `forge test`
- [ ] Coverage is adequate: `forge coverage`
- [ ] Code is audited (for production)
- [ ] Contracts are thoroughly reviewed
- [ ] Gas optimization is complete
- [ ] Deployment script is tested on testnet
- [ ] Environment variables are correct
- [ ] Private key is from a hardware wallet or secure source
- [ ] Multi-sig is set up (if applicable)
- [ ] Emergency pause mechanism is in place (if needed)

### Deploy to Mainnet

```bash
# IMPORTANT: Double-check everything before running this!

forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --broadcast \
  --verify \
  -vvvv

# Consider using --slow flag for better reliability
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --broadcast \
  --verify \
  --slow \
  -vvvv
```

### Mainnet Deployment with Hardware Wallet

```bash
# Using Ledger
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --ledger \
  --sender <YOUR_LEDGER_ADDRESS> \
  --broadcast \
  --verify

# Using Trezor
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --trezor \
  --sender <YOUR_TREZOR_ADDRESS> \
  --broadcast \
  --verify
```

## Contract Verification

### Automatic Verification During Deployment

```bash
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

### Manual Verification

```bash
# Verify contract on Etherscan
forge verify-contract <CONTRACT_ADDRESS> \
  src/SimpleToken.sol:SimpleToken \
  --chain sepolia \
  --etherscan-api-key $ETHERSCAN_API_KEY

# With constructor arguments
forge verify-contract <CONTRACT_ADDRESS> \
  src/SimpleToken.sol:SimpleToken \
  --chain sepolia \
  --constructor-args $(cast abi-encode "constructor(string,string,uint8)" "Simple Token" "SMPL" 18) \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Check verification status
forge verify-check <GUID> --chain sepolia
```

### Verify on Multiple Explorers

```bash
# Ethereum Mainnet
forge verify-contract $CONTRACT_ADDRESS \
  src/SimpleToken.sol:SimpleToken \
  --chain mainnet \
  --etherscan-api-key $ETHERSCAN_API_KEY

# Polygon
forge verify-contract $CONTRACT_ADDRESS \
  src/SimpleToken.sol:SimpleToken \
  --chain polygon \
  --etherscan-api-key $POLYGONSCAN_API_KEY

# Arbitrum
forge verify-contract $CONTRACT_ADDRESS \
  src/SimpleToken.sol:SimpleToken \
  --chain arbitrum \
  --etherscan-api-key $ARBISCAN_API_KEY

# Optimism
forge verify-contract $CONTRACT_ADDRESS \
  src/SimpleToken.sol:SimpleToken \
  --chain optimism \
  --etherscan-api-key $OPTIMISTIC_ETHERSCAN_API_KEY

# Base
forge verify-contract $CONTRACT_ADDRESS \
  src/SimpleToken.sol:SimpleToken \
  --chain base \
  --etherscan-api-key $BASESCAN_API_KEY
```

## Deployment Workflows

### Dry Run (Simulation)

Test deployment without broadcasting:

```bash
# Simulate deployment
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL

# This creates a dry-run folder in broadcast/ without actually deploying
```

### Resume Failed Deployment

If deployment fails partway through:

```bash
# Resume from where it failed
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --resume
```

### Multi-Chain Deployment

Deploy to multiple chains:

```bash
# Deploy to Sepolia
forge script script/Deploy.s.sol \
  --rpc-url $SEPOLIA_RPC_URL \
  --broadcast \
  --verify

# Deploy to Polygon Mumbai
forge script script/Deploy.s.sol \
  --rpc-url $MUMBAI_RPC_URL \
  --broadcast \
  --verify

# Deploy to Arbitrum Goerli
forge script script/Deploy.s.sol \
  --rpc-url $ARBITRUM_GOERLI_RPC_URL \
  --broadcast \
  --verify
```

### Deployment with Create2

For deterministic addresses:

```solidity
contract DeployWithCreate2 is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        bytes32 salt = keccak256("my-salt");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy with CREATE2 for deterministic address
        SimpleToken token = new SimpleToken{salt: salt}(
            "Simple Token",
            "SMPL",
            18
        );

        vm.stopBroadcast();
    }
}
```

## Advanced Patterns

### Deployment with Configuration

```solidity
contract DeployScript is Script {
    struct DeploymentConfig {
        string name;
        string symbol;
        uint8 decimals;
        uint256 initialSupply;
    }

    function run() external returns (SimpleToken) {
        // Load config based on chain
        DeploymentConfig memory config = _getConfig();

        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        SimpleToken token = new SimpleToken(
            config.name,
            config.symbol,
            config.decimals
        );

        vm.stopBroadcast();

        // Save deployment info
        _saveDeployment(address(token));

        return token;
    }

    function _getConfig() internal view returns (DeploymentConfig memory) {
        if (block.chainid == 1) {
            // Mainnet config
            return DeploymentConfig({
                name: "Production Token",
                symbol: "PROD",
                decimals: 18,
                initialSupply: 1_000_000e18
            });
        } else {
            // Testnet config
            return DeploymentConfig({
                name: "Test Token",
                symbol: "TEST",
                decimals: 18,
                initialSupply: 100_000e18
            });
        }
    }

    function _saveDeployment(address tokenAddress) internal {
        string memory json = "deployment";
        vm.serializeAddress(json, "tokenAddress", tokenAddress);
        vm.serializeUint(json, "chainId", block.chainid);
        vm.serializeUint(json, "timestamp", block.timestamp);
        string memory finalJson = vm.serializeAddress(json, "deployer", msg.sender);

        vm.writeJson(finalJson, "deployment-cache.json");
    }
}
```

### Deployment with Post-Deployment Setup

```solidity
contract DeployAndSetup is Script {
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy
        SimpleToken token = new SimpleToken("Token", "TKN", 18);

        // Post-deployment setup
        token.mint(0x123..., 1000e18);
        token.transferOwnership(0x456...);

        vm.stopBroadcast();
    }
}
```

### Multi-Contract Deployment

```solidity
contract DeployMultiple is Script {
    function run() external returns (
        SimpleToken token,
        TokenVesting vesting,
        Staking staking
    ) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy in order
        token = new SimpleToken("Token", "TKN", 18);
        vesting = new TokenVesting(address(token));
        staking = new Staking(address(token));

        // Configure contracts
        token.mint(address(vesting), 1_000_000e18);
        token.mint(address(staking), 500_000e18);

        vm.stopBroadcast();

        // Save all addresses
        _saveDeployments(address(token), address(vesting), address(staking));

        return (token, vesting, staking);
    }

    function _saveDeployments(
        address token,
        address vesting,
        address staking
    ) internal {
        string memory json = "deployments";
        vm.serializeAddress(json, "token", token);
        vm.serializeAddress(json, "vesting", vesting);
        string memory finalJson = vm.serializeAddress(json, "staking", staking);

        vm.writeJson(finalJson, "deployments.json");
    }
}
```

### Upgradeability Pattern (Proxy)

```solidity
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

contract DeployUpgradeable is Script {
    function run() external returns (address proxy) {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(deployerPrivateKey);

        // Deploy implementation
        MyContractV1 implementation = new MyContractV1();

        // Encode initialization call
        bytes memory initData = abi.encodeWithSelector(
            MyContractV1.initialize.selector,
            "arg1",
            "arg2"
        );

        // Deploy proxy
        proxy = address(new ERC1967Proxy(address(implementation), initData));

        vm.stopBroadcast();

        return proxy;
    }
}
```

## Best Practices

### 1. Use Environment Variables

```solidity
// Good
uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

// Bad - Never hardcode private keys!
uint256 deployerPrivateKey = 0x123...;
```

### 2. Save Deployment Information

```solidity
function _saveDeployment(address contractAddress) internal {
    string memory json = "deployment";
    vm.serializeAddress(json, "address", contractAddress);
    vm.serializeUint(json, "chainId", block.chainid);
    string memory finalJson = vm.serializeUint(json, "timestamp", block.timestamp);

    vm.writeJson(finalJson, "deployment-cache.json");
}
```

### 3. Test Deployment Scripts

```solidity
contract DeployScriptTest is Test {
    DeployScript public deployScript;

    function setUp() public {
        deployScript = new DeployScript();
    }

    function test_Deployment() public {
        SimpleToken token = deployScript.run();

        assertEq(token.name(), "Simple Token");
        assertEq(token.symbol(), "SMPL");
        assertEq(token.decimals(), 18);
    }
}
```

### 4. Use Deterministic Deployments

Use CREATE2 for consistent addresses across chains:

```solidity
bytes32 salt = bytes32(uint256(1));
SimpleToken token = new SimpleToken{salt: salt}("Token", "TKN", 18);
```

### 5. Verify Immediately

Always verify contracts immediately after deployment:

```bash
forge script script/Deploy.s.sol \
  --rpc-url $RPC_URL \
  --broadcast \
  --verify  # Include this flag
```

### 6. Use Hardware Wallets for Mainnet

For mainnet deployments, use hardware wallets:

```bash
forge script script/Deploy.s.sol \
  --rpc-url $MAINNET_RPC_URL \
  --ledger \
  --sender <YOUR_ADDRESS> \
  --broadcast
```

### 7. Add Deployment Logging

```solidity
import {console} from "forge-std/console.sol";

console.log("Deploying SimpleToken...");
SimpleToken token = new SimpleToken("Token", "TKN", 18);
console.log("SimpleToken deployed at:", address(token));
console.log("Total supply:", token.totalSupply());
```

### 8. Implement Deployment Checks

```solidity
// After deployment, verify configuration
require(token.owner() == msg.sender, "Owner not set correctly");
require(token.totalSupply() > 0, "No initial supply");
console.log("All deployment checks passed");
```

### 9. Use Gas Estimation

```bash
# Estimate gas before deploying
forge script script/Deploy.s.sol --rpc-url $RPC_URL --estimate-gas
```

### 10. Keep Deployment Scripts Simple

Break complex deployments into multiple scripts:

```
script/
├── 01_DeployToken.s.sol
├── 02_DeployVesting.s.sol
├── 03_DeployStaking.s.sol
└── 04_ConfigureAll.s.sol
```

## Troubleshooting

### Transaction Underpriced

```bash
# Increase gas price
forge script script/Deploy.s.sol \
  --rpc-url $RPC_URL \
  --broadcast \
  --gas-price 50gwei
```

### Nonce Issues

```bash
# Manually set nonce
forge script script/Deploy.s.sol \
  --rpc-url $RPC_URL \
  --broadcast \
  --nonce 42
```

### Verification Failed

```bash
# Flatten contract and verify manually
forge flatten src/SimpleToken.sol > SimpleToken.flat.sol

# Then verify on Etherscan UI using the flattened file
```

### RPC Rate Limiting

```bash
# Use --slow flag
forge script script/Deploy.s.sol \
  --rpc-url $RPC_URL \
  --broadcast \
  --slow
```

## Network Configurations

Common RPC URLs (get your own API keys):

```bash
# Mainnets
MAINNET_RPC_URL=https://eth-mainnet.g.alchemy.com/v2/YOUR_KEY
POLYGON_RPC_URL=https://polygon-mainnet.g.alchemy.com/v2/YOUR_KEY
ARBITRUM_RPC_URL=https://arb-mainnet.g.alchemy.com/v2/YOUR_KEY
OPTIMISM_RPC_URL=https://opt-mainnet.g.alchemy.com/v2/YOUR_KEY
BASE_RPC_URL=https://base-mainnet.g.alchemy.com/v2/YOUR_KEY

# Testnets
SEPOLIA_RPC_URL=https://eth-sepolia.g.alchemy.com/v2/YOUR_KEY
GOERLI_RPC_URL=https://eth-goerli.g.alchemy.com/v2/YOUR_KEY
MUMBAI_RPC_URL=https://polygon-mumbai.g.alchemy.com/v2/YOUR_KEY
```

## Additional Resources

- [Foundry Book - Deploying](https://book.getfoundry.sh/tutorials/solidity-scripting)
- [Foundry Book - Scripts](https://book.getfoundry.sh/reference/forge/forge-script)
- [Foundry Book - Verification](https://book.getfoundry.sh/reference/forge/forge-verify-contract)
- [OpenZeppelin - Upgrades](https://docs.openzeppelin.com/upgrades-plugins/)
