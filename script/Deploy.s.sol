// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {console} from "forge-std/console.sol";
import {SimpleToken} from "../src/SimpleToken.sol";

/**
 * @title DeployScript
 * @notice Deployment script for SimpleToken contract
 * @dev Run with: forge script script/Deploy.s.sol --rpc-url <RPC_URL> --broadcast
 */
contract DeployScript is Script {
    // Deployment configuration
    string public constant TOKEN_NAME = "Simple Token";
    string public constant TOKEN_SYMBOL = "SMPL";
    uint8 public constant TOKEN_DECIMALS = 18;

    // Deployment cache file path
    string public constant DEPLOYMENT_CACHE_FILE = "deployment-cache.json";

    function run() external returns (SimpleToken) {
        // Load deployer private key from environment
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // Start broadcasting transactions
        vm.startBroadcast(deployerPrivateKey);

        // Deploy the token
        console.log("Deploying SimpleToken...");
        console.log("Token Name:", TOKEN_NAME);
        console.log("Token Symbol:", TOKEN_SYMBOL);
        console.log("Token Decimals:", TOKEN_DECIMALS);

        SimpleToken token = new SimpleToken(
            TOKEN_NAME,
            TOKEN_SYMBOL,
            TOKEN_DECIMALS
        );

        console.log("SimpleToken deployed at:", address(token));
        console.log("Deployer:", msg.sender);
        console.log("Initial Supply:", token.totalSupply());
        console.log("Max Supply:", token.MAX_SUPPLY());

        // Stop broadcasting
        vm.stopBroadcast();

        // Save deployment information
        _saveDeployment(address(token), msg.sender);

        return token;
    }

    /**
     * @notice Saves deployment information to a JSON file
     * @dev Uses vm.writeJson to cache deployment data
     * @param tokenAddress The deployed token address
     * @param deployer The deployer address
     */
    function _saveDeployment(address tokenAddress, address deployer) internal {
        // Create deployment data JSON
        string memory json = "deployment";

        vm.serializeString(json, "contractName", "SimpleToken");
        vm.serializeAddress(json, "tokenAddress", tokenAddress);
        vm.serializeAddress(json, "deployer", deployer);
        vm.serializeUint(json, "deploymentTimestamp", block.timestamp);
        vm.serializeUint(json, "chainId", block.chainid);

        string memory finalJson = vm.serializeString(json, "network", _getNetworkName());

        // Write to file
        vm.writeJson(finalJson, DEPLOYMENT_CACHE_FILE);

        console.log("\nDeployment information saved to:", DEPLOYMENT_CACHE_FILE);
    }

    /**
     * @notice Gets the network name based on chain ID
     * @return Network name string
     */
    function _getNetworkName() internal view returns (string memory) {
        uint256 chainId = block.chainid;

        if (chainId == 1) return "mainnet";
        if (chainId == 5) return "goerli";
        if (chainId == 11155111) return "sepolia";
        if (chainId == 137) return "polygon";
        if (chainId == 80001) return "mumbai";
        if (chainId == 42161) return "arbitrum";
        if (chainId == 10) return "optimism";
        if (chainId == 8453) return "base";
        if (chainId == 31337) return "anvil";

        return "unknown";
    }

    /**
     * @notice Helper function to load previous deployment data
     * @dev Uses vm.parseJson to read cached deployment data
     * @return tokenAddress The previously deployed token address
     */
    function loadDeployment() public view returns (address tokenAddress) {
        try vm.readFile(DEPLOYMENT_CACHE_FILE) returns (string memory data) {
            bytes memory parsedJson = vm.parseJson(data);
            tokenAddress = abi.decode(parsedJson, (address));
            console.log("Loaded previous deployment:", tokenAddress);
        } catch {
            console.log("No previous deployment found");
            tokenAddress = address(0);
        }
    }
}