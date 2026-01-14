// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {console} from "forge-std/console.sol";

/**
 * @title BaseTest
 * @notice Base test contract that all test files inherit from
 * @dev Provides common test utilities, helpers, and setup
 */
abstract contract BaseTest is Test {
    // Common test addresses
    address public alice;
    address public bob;
    address public charlie;
    address public deployer;
    address public attacker;

    // Common private keys for signing
    uint256 public alicePrivateKey;
    uint256 public bobPrivateKey;

    // Common test values
    uint256 public constant INITIAL_BALANCE = 100 ether;
    uint256 public constant DEFAULT_ANVIL_KEY = 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;

    /**
     * @notice Sets up common test environment
     * @dev Called before each test function
     */
    function setUp() public virtual {
        // Create labeled test addresses
        deployer = address(this);
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        charlie = makeAddr("charlie");
        attacker = makeAddr("attacker");

        // Generate private keys for signing tests
        alicePrivateKey = 0xa11ce;
        bobPrivateKey = 0xb0b;

        // Fund test accounts with ETH
        vm.deal(alice, INITIAL_BALANCE);
        vm.deal(bob, INITIAL_BALANCE);
        vm.deal(charlie, INITIAL_BALANCE);
        vm.deal(attacker, INITIAL_BALANCE);

        // Label addresses for better trace output
        vm.label(alice, "Alice");
        vm.label(bob, "Bob");
        vm.label(charlie, "Charlie");
        vm.label(deployer, "Deployer");
        vm.label(attacker, "Attacker");
    }

    /**
     * @notice Helper function to move time forward
     * @param duration Time in seconds to move forward
     */
    function skipTime(uint256 duration) public {
        vm.warp(block.timestamp + duration);
    }

    /**
     * @notice Helper function to move to a specific timestamp
     * @param timestamp Target timestamp
     */
    function goToTimestamp(uint256 timestamp) public {
        vm.warp(timestamp);
    }

    /**
     * @notice Helper function to move blocks forward
     * @param numberOfBlocks Number of blocks to mine
     */
    function mineBlocks(uint256 numberOfBlocks) public {
        vm.roll(block.number + numberOfBlocks);
    }

    /**
     * @notice Helper to check if an address has a specific ETH balance
     * @param account Address to check
     * @param expectedBalance Expected balance in wei
     */
    function assertEthBalance(address account, uint256 expectedBalance) public view {
        assertEq(account.balance, expectedBalance, "ETH balance mismatch");
    }

    /**
     * @notice Helper to log test section headers
     * @param description Section description
     */
    function logSection(string memory description) public view {
        console.log("========================================");
        console.log(description);
        console.log("========================================");
    }

    /**
     * @notice Helper to expect a specific custom error
     * @param errorSelector The 4-byte error selector
     */
    function expectCustomError(bytes4 errorSelector) public {
        vm.expectRevert(errorSelector);
    }

    /**
     * @notice Utility to generate a random address
     * @param seed Seed for randomness
     */
    function randomAddress(uint256 seed) public pure returns (address) {
        return address(uint160(uint256(keccak256(abi.encodePacked(seed)))));
    }

    /**
     * @notice Utility to create a realistic user address with balance
     * @param name Label for the address
     * @param balance ETH balance to fund
     */
    function createUser(string memory name, uint256 balance) public returns (address) {
        address user = makeAddr(name);
        vm.deal(user, balance);
        vm.label(user, name);
        return user;
    }
}