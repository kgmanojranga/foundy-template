// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {BaseTest} from "./BaseTest.sol";
import {SimpleToken} from "../src/SimpleToken.sol";
import {console} from "forge-std/console.sol";

/**
 * @title SimpleTokenTest
 * @notice Comprehensive test suite for SimpleToken contract
 * @dev Demonstrates unit tests, fuzz tests, and Foundry cheatcodes
 */
contract SimpleTokenTest is BaseTest {
    SimpleToken public token;

    string public constant TOKEN_NAME = "Simple Token";
    string public constant TOKEN_SYMBOL = "SMPL";
    uint8 public constant TOKEN_DECIMALS = 18;

    // Events to test (must match contract events)
    event TokensMinted(address indexed to, uint256 amount);
    event TokensBurned(address indexed from, uint256 amount);
    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);
    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // Custom errors to test
    error Unauthorized();
    error ExceedsMaxSupply();
    error InvalidAddress();
    error InvalidAmount();

    function setUp() public override {
        super.setUp();

        // Deploy token contract as deployer
        token = new SimpleToken(TOKEN_NAME, TOKEN_SYMBOL, TOKEN_DECIMALS);

        // Label the token contract for better traces
        vm.label(address(token), "SimpleToken");

        console.log("Token deployed at:", address(token));
        console.log("Initial supply:", token.totalSupply());
    }

    /*//////////////////////////////////////////////////////////////
                            DEPLOYMENT TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Deployment() public view {
        assertEq(token.getName(), TOKEN_NAME);
        assertEq(token.getSymbol(), TOKEN_SYMBOL);
        assertEq(token.getDecimals(), TOKEN_DECIMALS);
        assertEq(token.owner(), deployer);
    }

    function test_InitialSupply() public view {
        uint256 expectedSupply = 100_000 * 10**TOKEN_DECIMALS;
        assertEq(token.totalSupply(), expectedSupply);
        assertEq(token.balanceOf(deployer), expectedSupply);
    }

    function test_MaxSupply() public view {
        assertEq(token.MAX_SUPPLY(), 1_000_000 * 10**TOKEN_DECIMALS);
    }

    /*//////////////////////////////////////////////////////////////
                            TRANSFER TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Transfer() public {
        uint256 amount = 1000 * 10**TOKEN_DECIMALS;

        // Deployer transfers to Alice
        vm.expectEmit(true, true, false, true);
        emit Transfer(deployer, alice, amount);

        bool success = token.transfer(alice, amount);

        assertTrue(success);
        assertEq(token.balanceOf(alice), amount);
        assertEq(token.balanceOf(deployer), token.totalSupply() - amount);
    }

    function test_TransferFrom() public {
        uint256 amount = 1000 * 10**TOKEN_DECIMALS;

        // Deployer approves Alice
        token.approve(alice, amount);

        // Alice transfers from deployer to bob using vm.prank
        vm.prank(alice);
        vm.expectEmit(true, true, false, true);
        emit Transfer(deployer, bob, amount);

        bool success = token.transferFrom(deployer, bob, amount);

        assertTrue(success);
        assertEq(token.balanceOf(bob), amount);
        assertEq(token.allowance(deployer, alice), 0);
    }

    function test_Approve() public {
        uint256 amount = 5000 * 10**TOKEN_DECIMALS;

        vm.expectEmit(true, true, false, true);
        emit Approval(deployer, alice, amount);

        token.approve(alice, amount);
        assertEq(token.allowance(deployer, alice), amount);
    }

    /*//////////////////////////////////////////////////////////////
                            MINTING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Mint() public {
        uint256 mintAmount = 10_000 * 10**TOKEN_DECIMALS;

        vm.expectEmit(true, false, false, true);
        emit TokensMinted(alice, mintAmount);

        token.mint(alice, mintAmount);

        assertEq(token.balanceOf(alice), mintAmount);
        assertEq(token.totalSupply(), 100_000 * 10**TOKEN_DECIMALS + mintAmount);
    }

    function test_RevertWhen_NonOwnerMints() public {
        uint256 mintAmount = 1000 * 10**TOKEN_DECIMALS;

        // Alice tries to mint (not owner)
        vm.prank(alice);
        vm.expectRevert(Unauthorized.selector);
        token.mint(bob, mintAmount);
    }

    function test_RevertWhen_MintToZeroAddress() public {
        vm.expectRevert(InvalidAddress.selector);
        token.mint(address(0), 1000);
    }

    function test_RevertWhen_MintZeroAmount() public {
        vm.expectRevert(InvalidAmount.selector);
        token.mint(alice, 0);
    }

    function test_RevertWhen_MintExceedsMaxSupply() public {
        uint256 maxSupply = token.MAX_SUPPLY();
        uint256 currentSupply = token.totalSupply();
        uint256 excessAmount = maxSupply - currentSupply + 1;

        vm.expectRevert(ExceedsMaxSupply.selector);
        token.mint(alice, excessAmount);
    }

    /*//////////////////////////////////////////////////////////////
                            BURNING TESTS
    //////////////////////////////////////////////////////////////*/

    function test_Burn() public {
        uint256 burnAmount = 1000 * 10**TOKEN_DECIMALS;
        uint256 initialSupply = token.totalSupply();
        uint256 initialBalance = token.balanceOf(deployer);

        vm.expectEmit(true, false, false, true);
        emit TokensBurned(deployer, burnAmount);

        token.burn(burnAmount);

        assertEq(token.balanceOf(deployer), initialBalance - burnAmount);
        assertEq(token.totalSupply(), initialSupply - burnAmount);
    }

    function test_RevertWhen_BurnZeroAmount() public {
        vm.expectRevert(InvalidAmount.selector);
        token.burn(0);
    }

    function test_RevertWhen_BurnExceedsBalance() public {
        uint256 balance = token.balanceOf(alice);

        vm.prank(alice);
        vm.expectRevert(InvalidAmount.selector);
        token.burn(balance + 1);
    }

    /*//////////////////////////////////////////////////////////////
                        OWNERSHIP TESTS
    //////////////////////////////////////////////////////////////*/

    function test_TransferOwnership() public {
        vm.expectEmit(true, true, false, false);
        emit OwnershipTransferred(deployer, alice);

        token.transferOwnership(alice);

        assertEq(token.owner(), alice);
    }

    function test_RevertWhen_NonOwnerTransfersOwnership() public {
        vm.prank(attacker);
        vm.expectRevert(Unauthorized.selector);
        token.transferOwnership(attacker);
    }

    function test_RevertWhen_TransferOwnershipToZeroAddress() public {
        vm.expectRevert(InvalidAddress.selector);
        token.transferOwnership(address(0));
    }

    function test_NewOwnerCanMint() public {
        // Transfer ownership to Alice
        token.transferOwnership(alice);

        // Alice mints as new owner
        uint256 mintAmount = 5000 * 10**TOKEN_DECIMALS;

        vm.prank(alice);
        token.mint(bob, mintAmount);

        assertEq(token.balanceOf(bob), mintAmount);
    }

    /*//////////////////////////////////////////////////////////////
                            FUZZ TESTS
    //////////////////////////////////////////////////////////////*/

    /// @dev Fuzz test: anyone should be able to transfer their own tokens
    function testFuzz_Transfer(address to, uint256 amount) public {
        // Use vm.assume to filter out invalid inputs
        vm.assume(to != address(0));
        vm.assume(amount > 0 && amount <= token.balanceOf(deployer));

        uint256 initialDeployerBalance = token.balanceOf(deployer);
        uint256 initialToBalance = token.balanceOf(to);

        token.transfer(to, amount);

        assertEq(token.balanceOf(deployer), initialDeployerBalance - amount);

        // Handle the case where deployer transfers to themselves
        if (to == deployer) {
            assertEq(token.balanceOf(to), initialDeployerBalance);
        } else {
            assertEq(token.balanceOf(to), initialToBalance + amount);
        }
    }

    /// @dev Fuzz test: minting should never exceed max supply
    function testFuzz_MintCannotExceedMaxSupply(uint256 amount) public {
        vm.assume(amount > 0);

        uint256 maxSupply = token.MAX_SUPPLY();
        uint256 currentSupply = token.totalSupply();
        uint256 availableToMint = maxSupply - currentSupply;

        // Check if minting would exceed max supply
        if (amount > availableToMint) {
            vm.expectRevert(ExceedsMaxSupply.selector);
            token.mint(alice, amount);
        } else {
            token.mint(alice, amount);
            assertLe(token.totalSupply(), maxSupply);
        }
    }

    /// @dev Fuzz test: burning should never make balance negative
    function testFuzz_BurnCannotExceedBalance(uint256 burnAmount) public {
        vm.assume(burnAmount > 0);

        uint256 balance = token.balanceOf(deployer);

        if (burnAmount > balance) {
            vm.expectRevert(InvalidAmount.selector);
            token.burn(burnAmount);
        } else {
            uint256 initialSupply = token.totalSupply();
            token.burn(burnAmount);
            assertEq(token.balanceOf(deployer), balance - burnAmount);
            assertEq(token.totalSupply(), initialSupply - burnAmount);
        }
    }

    /// @dev Fuzz test: approve should always set the correct allowance
    function testFuzz_Approve(address spender, uint256 amount) public {
        vm.assume(spender != address(0));

        token.approve(spender, amount);
        assertEq(token.allowance(deployer, spender), amount);
    }

    /*//////////////////////////////////////////////////////////////
                        TIME-BASED TESTS (vm.warp)
    //////////////////////////////////////////////////////////////*/

    function test_TransferAfterTimeDelay() public {
        uint256 amount = 1000 * 10**TOKEN_DECIMALS;

        // Record initial timestamp
        uint256 initialTime = block.timestamp;

        // Move time forward by 1 day
        skipTime(1 days);

        // Verify time has moved
        assertEq(block.timestamp, initialTime + 1 days);

        // Transfer should still work after time passes
        token.transfer(alice, amount);
        assertEq(token.balanceOf(alice), amount);
    }

    function test_MultipleActionsAcrossTime() public {
        // Day 1: Mint to Alice
        token.mint(alice, 5000 * 10**TOKEN_DECIMALS);

        // Day 2: Alice transfers to Bob
        skipTime(1 days);
        vm.prank(alice);
        token.transfer(bob, 2000 * 10**TOKEN_DECIMALS);

        // Day 3: Bob burns tokens
        skipTime(1 days);
        vm.prank(bob);
        token.burn(1000 * 10**TOKEN_DECIMALS);

        assertEq(token.balanceOf(alice), 3000 * 10**TOKEN_DECIMALS);
        assertEq(token.balanceOf(bob), 1000 * 10**TOKEN_DECIMALS);
    }

    /*//////////////////////////////////////////////////////////////
                        COMPLEX SCENARIO TESTS
    //////////////////////////////////////////////////////////////*/

    function test_ComplexScenario_MultipleUsersAndActions() public {
        logSection("Complex Multi-User Scenario");

        // Setup: Mint tokens to multiple users
        token.mint(alice, 10_000 * 10**TOKEN_DECIMALS);
        token.mint(bob, 10_000 * 10**TOKEN_DECIMALS);
        token.mint(charlie, 10_000 * 10**TOKEN_DECIMALS);

        // Alice approves Bob
        vm.prank(alice);
        token.approve(bob, 5_000 * 10**TOKEN_DECIMALS);

        // Bob transfers from Alice to Charlie
        vm.prank(bob);
        token.transferFrom(alice, charlie, 5_000 * 10**TOKEN_DECIMALS);

        // Charlie burns half their balance
        vm.prank(charlie);
        token.burn(7_500 * 10**TOKEN_DECIMALS);

        // Verify final balances
        assertEq(token.balanceOf(alice), 5_000 * 10**TOKEN_DECIMALS);
        assertEq(token.balanceOf(bob), 10_000 * 10**TOKEN_DECIMALS);
        assertEq(token.balanceOf(charlie), 7_500 * 10**TOKEN_DECIMALS);

        console.log("Final Alice balance:", token.balanceOf(alice));
        console.log("Final Bob balance:", token.balanceOf(bob));
        console.log("Final Charlie balance:", token.balanceOf(charlie));
        console.log("Final total supply:", token.totalSupply());
    }

    /*//////////////////////////////////////////////////////////////
                        INVARIANT CHECKS
    //////////////////////////////////////////////////////////////*/

    function test_Invariant_TotalSupplyNeverExceedsMax() public {
        // Mint up to near max
        uint256 maxSupply = token.MAX_SUPPLY();
        uint256 currentSupply = token.totalSupply();
        uint256 remaining = maxSupply - currentSupply;

        token.mint(alice, remaining);

        assertEq(token.totalSupply(), maxSupply);

        // Attempting to mint more should fail
        vm.expectRevert(ExceedsMaxSupply.selector);
        token.mint(bob, 1);
    }

    function test_Invariant_SumOfBalancesEqualsTotalSupply() public {
        // Distribute tokens
        token.mint(alice, 5_000 * 10**TOKEN_DECIMALS);
        token.mint(bob, 3_000 * 10**TOKEN_DECIMALS);
        token.transfer(charlie, 2_000 * 10**TOKEN_DECIMALS);

        uint256 sumOfBalances = token.balanceOf(deployer)
            + token.balanceOf(alice)
            + token.balanceOf(bob)
            + token.balanceOf(charlie);

        assertEq(sumOfBalances, token.totalSupply());
    }
}
