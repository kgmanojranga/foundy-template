# Testing Guide

A comprehensive guide to testing smart contracts with Foundry.

## Table of Contents

- [Testing Philosophy](#testing-philosophy)
- [Test Structure](#test-structure)
- [Writing Tests](#writing-tests)
- [Foundry Cheatcodes](#foundry-cheatcodes)
- [Fuzz Testing](#fuzz-testing)
- [Invariant Testing](#invariant-testing)
- [Advanced Patterns](#advanced-patterns)
- [Best Practices](#best-practices)

## Testing Philosophy

Foundry encourages writing tests in Solidity, which provides several advantages:

1. **Same Language**: Write tests in the same language as your contracts
2. **Speed**: Tests run extremely fast compared to JavaScript tests
3. **Type Safety**: Leverage Solidity's type system
4. **Gas Reporting**: Built-in gas usage tracking
5. **Fuzz Testing**: Property-based testing out of the box

## Test Structure

### Basic Test Layout

```solidity
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyContract} from "../src/MyContract.sol";

contract MyContractTest is Test {
    MyContract public myContract;

    // Runs before each test
    function setUp() public {
        myContract = new MyContract();
    }

    // Test function must start with "test"
    function test_BasicFunctionality() public {
        // Your test code here
    }

    // Test that should revert
    function testFail_RevertCase() public {
        // This test passes if it reverts
    }

    // Fuzz test
    function testFuzz_WithRandomInputs(uint256 x) public {
        // Runs with multiple random values of x
    }
}
```

### Test Naming Conventions

Foundry recognizes tests by their function names:

- `test*`: Standard test function
- `testFail*`: Test expected to revert (deprecated, use `vm.expectRevert` instead)
- `testFuzz*`: Fuzz test with random inputs
- `invariant*`: Invariant test (stateful fuzzing)

### BaseTest Pattern (Recommended)

Create a base test contract with common utilities:

```solidity
// test/BaseTest.sol
abstract contract BaseTest is Test {
    address public alice;
    address public bob;

    function setUp() public virtual {
        alice = makeAddr("alice");
        bob = makeAddr("bob");

        vm.deal(alice, 100 ether);
        vm.deal(bob, 100 ether);

        vm.label(alice, "Alice");
        vm.label(bob, "Bob");
    }

    // Helper functions
    function skipTime(uint256 duration) public {
        vm.warp(block.timestamp + duration);
    }
}
```

Then inherit from it:

```solidity
contract MyContractTest is BaseTest {
    function setUp() public override {
        super.setUp();
        // Additional setup
    }
}
```

## Writing Tests

### Basic Assertions

```solidity
function test_Assertions() public {
    // Equality
    assertEq(1, 1, "Values should be equal");
    assertEq(alice, alice);

    // Boolean
    assertTrue(true, "Should be true");
    assertFalse(false, "Should be false");

    // Comparisons
    assertGt(10, 5, "10 should be greater than 5");
    assertGe(10, 10, "10 should be >= 10");
    assertLt(5, 10, "5 should be less than 10");
    assertLe(10, 10, "10 should be <= 10");

    // Approximate equality (for floating point)
    assertApproxEqAbs(100, 99, 1, "Within 1 unit");
    assertApproxEqRel(100, 99, 0.01e18, "Within 1%");
}
```

### Testing Events

```solidity
function test_EventEmission() public {
    // Expect an event to be emitted
    vm.expectEmit(true, true, false, true);
    emit Transfer(alice, bob, 100);

    // Call function that should emit the event
    token.transfer(bob, 100);
}
```

The `vm.expectEmit` parameters:
1. Check 1st indexed topic (from)
2. Check 2nd indexed topic (to)
3. Check 3rd indexed topic (not used here)
4. Check data (amount)

### Testing Reverts

```solidity
function test_RevertWithCustomError() public {
    // Expect specific custom error
    vm.expectRevert(MyContract.Unauthorized.selector);
    myContract.restrictedFunction();
}

function test_RevertWithMessage() public {
    // Expect revert with message
    vm.expectRevert("Insufficient balance");
    myContract.withdraw(1000);
}

function test_RevertWithAnyError() public {
    // Expect any revert
    vm.expectRevert();
    myContract.failingFunction();
}
```

## Foundry Cheatcodes

Cheatcodes are special functions that manipulate the EVM state during testing.

### Address Manipulation

```solidity
function test_AddressManipulation() public {
    // Set msg.sender for next call
    vm.prank(alice);
    myContract.ownerOnlyFunction();

    // Set msg.sender for all subsequent calls
    vm.startPrank(alice);
    myContract.function1();
    myContract.function2();
    vm.stopPrank();

    // Create labeled address
    address user = makeAddr("user");

    // Label existing address
    vm.label(address(myContract), "MyContract");

    // Fund address with ETH
    vm.deal(alice, 100 ether);
}
```

### Time Manipulation

```solidity
function test_TimeManipulation() public {
    // Get current timestamp
    uint256 start = block.timestamp;

    // Move time forward
    vm.warp(start + 1 days);
    assertEq(block.timestamp, start + 1 days);

    // Move blocks forward
    vm.roll(block.number + 100);
    assertEq(block.number, 100);
}
```

### Storage Manipulation

```solidity
function test_StorageManipulation() public {
    // Read storage slot
    bytes32 slot = vm.load(address(myContract), bytes32(uint256(0)));

    // Write to storage slot
    vm.store(
        address(myContract),
        bytes32(uint256(0)),
        bytes32(uint256(123))
    );

    // Record all storage reads/writes
    vm.record();
    myContract.someFunction();
    (bytes32[] memory reads, bytes32[] memory writes) = vm.accesses(address(myContract));
}
```

### Mock Calls

```solidity
function test_MockCall() public {
    // Mock a specific call
    vm.mockCall(
        address(oracle),
        abi.encodeWithSelector(IOracle.getPrice.selector),
        abi.encode(1000)
    );

    // Now oracle.getPrice() will return 1000
    assertEq(oracle.getPrice(), 1000);

    // Clear mock
    vm.clearMockedCalls();
}
```

### Snapshots

```solidity
function test_Snapshot() public {
    uint256 balanceBefore = token.balanceOf(alice);

    // Create snapshot
    uint256 snapshot = vm.snapshot();

    // Do some operations
    token.transfer(bob, 100);
    assertEq(token.balanceOf(alice), balanceBefore - 100);

    // Revert to snapshot
    vm.revertTo(snapshot);
    assertEq(token.balanceOf(alice), balanceBefore);
}
```

### Environment Variables

```solidity
function test_EnvironmentVariables() public {
    // Read environment variable
    string memory rpcUrl = vm.envString("SEPOLIA_RPC_URL");
    uint256 privateKey = vm.envUint("PRIVATE_KEY");
    address deployer = vm.envAddress("DEPLOYER_ADDRESS");

    // Check if env var exists
    bool exists = vm.envExists("MY_VAR");
}
```

## Fuzz Testing

Fuzz testing automatically generates random inputs to test your contracts.

### Basic Fuzz Test

```solidity
function testFuzz_Transfer(address to, uint256 amount) public {
    // Use vm.assume to filter inputs
    vm.assume(to != address(0));
    vm.assume(amount <= token.balanceOf(address(this)));

    uint256 balanceBefore = token.balanceOf(address(this));
    token.transfer(to, amount);

    assertEq(token.balanceOf(address(this)), balanceBefore - amount);
}
```

### Bounded Fuzz Testing

```solidity
function testFuzz_TransferBounded(uint256 amount) public {
    // Bound amount to valid range
    amount = bound(amount, 1, token.balanceOf(address(this)));

    token.transfer(alice, amount);
    assertLe(token.balanceOf(alice), token.balanceOf(address(this)));
}
```

### Advanced Fuzz Testing

```solidity
function testFuzz_ComplexScenario(
    address[3] memory users,
    uint256[3] memory amounts
) public {
    // Filter invalid inputs
    for (uint256 i = 0; i < users.length; i++) {
        vm.assume(users[i] != address(0));
        vm.assume(amounts[i] > 0 && amounts[i] < 1e18);
    }

    // Test complex scenario
    for (uint256 i = 0; i < users.length; i++) {
        token.mint(users[i], amounts[i]);
        assertEq(token.balanceOf(users[i]), amounts[i]);
    }
}
```

### Configuring Fuzz Tests

In `foundry.toml`:

```toml
[fuzz]
runs = 256              # Number of fuzz runs
max_test_rejects = 65536 # Max rejections from vm.assume
seed = "0x1"            # Seed for reproducibility
```

Run with custom settings:

```bash
forge test --fuzz-runs 10000
forge test --fuzz-seed 42
```

## Invariant Testing

Invariant tests check that certain properties hold across many randomized actions.

### Basic Invariant Test

```solidity
contract InvariantTest is Test {
    MyContract public myContract;
    InvariantHandler public handler;

    function setUp() public {
        myContract = new MyContract();
        handler = new InvariantHandler(myContract);

        // Set handler as target for invariant testing
        targetContract(address(handler));
    }

    // Invariant: total supply should never exceed max
    function invariant_TotalSupplyNeverExceedsMax() public view {
        assertLe(myContract.totalSupply(), myContract.MAX_SUPPLY());
    }

    // Invariant: sum of balances equals total supply
    function invariant_SumOfBalancesEqualsTotalSupply() public view {
        uint256 sum = 0;
        for (uint256 i = 0; i < handler.users().length; i++) {
            sum += myContract.balanceOf(handler.users(i));
        }
        assertEq(sum, myContract.totalSupply());
    }
}
```

### Handler Pattern

```solidity
contract InvariantHandler is Test {
    MyContract public myContract;
    address[] public users;

    constructor(MyContract _myContract) {
        myContract = _myContract;

        // Create test users
        users.push(makeAddr("alice"));
        users.push(makeAddr("bob"));
        users.push(makeAddr("charlie"));
    }

    // Handler functions that will be called randomly
    function mint(uint256 userIndex, uint256 amount) public {
        userIndex = bound(userIndex, 0, users.length - 1);
        amount = bound(amount, 0, 1000e18);

        vm.prank(myContract.owner());
        myContract.mint(users[userIndex], amount);
    }

    function transfer(uint256 fromIndex, uint256 toIndex, uint256 amount) public {
        fromIndex = bound(fromIndex, 0, users.length - 1);
        toIndex = bound(toIndex, 0, users.length - 1);

        address from = users[fromIndex];
        address to = users[toIndex];

        amount = bound(amount, 0, myContract.balanceOf(from));

        if (amount > 0) {
            vm.prank(from);
            myContract.transfer(to, amount);
        }
    }
}
```

## Advanced Patterns

### Testing with Forked State

```solidity
function test_ForkMainnet() public {
    // Fork mainnet at specific block
    vm.createSelectFork(vm.envString("MAINNET_RPC_URL"), 18_000_000);

    // Interact with mainnet contracts
    IERC20 usdc = IERC20(0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48);
    uint256 balance = usdc.balanceOf(alice);

    // Can also select different forks
    uint256 fork1 = vm.createFork(vm.envString("MAINNET_RPC_URL"));
    uint256 fork2 = vm.createFork(vm.envString("SEPOLIA_RPC_URL"));

    vm.selectFork(fork1);
    // Test on mainnet

    vm.selectFork(fork2);
    // Test on sepolia
}
```

### Testing with Signatures

```solidity
function test_WithSignature() public {
    uint256 privateKey = 0xa11ce;
    address signer = vm.addr(privateKey);

    bytes32 digest = keccak256("Sign this message");

    // Create signature
    (uint8 v, bytes32 r, bytes32 s) = vm.sign(privateKey, digest);

    // Verify signature
    address recovered = ecrecover(digest, v, r, s);
    assertEq(recovered, signer);
}
```

### Testing Access Control

```solidity
function test_OnlyOwnerCanMint() public {
    // Owner can mint
    myContract.mint(alice, 1000);
    assertEq(token.balanceOf(alice), 1000);

    // Non-owner cannot mint
    vm.prank(alice);
    vm.expectRevert(Unauthorized.selector);
    myContract.mint(bob, 1000);
}
```

### Testing Complex Scenarios

```solidity
function test_ComplexScenario() public {
    // Setup initial state
    token.mint(alice, 10000);
    token.mint(bob, 10000);

    // Time-based operations
    vm.warp(block.timestamp + 1 days);

    // Multiple user interactions
    vm.startPrank(alice);
    token.approve(address(this), 5000);
    vm.stopPrank();

    // Transfer from
    token.transferFrom(alice, bob, 5000);

    // Verify final state
    assertEq(token.balanceOf(alice), 5000);
    assertEq(token.balanceOf(bob), 15000);
}
```

## Best Practices

### 1. Use Descriptive Test Names

```solidity
// Good
function test_TransferRevertsWhenInsufficientBalance() public { }

// Bad
function test_Transfer() public { }
```

### 2. Test One Thing Per Test

```solidity
// Good
function test_MintIncreasesBalance() public {
    uint256 balanceBefore = token.balanceOf(alice);
    token.mint(alice, 100);
    assertEq(token.balanceOf(alice), balanceBefore + 100);
}

function test_MintIncreasesTotalSupply() public {
    uint256 supplyBefore = token.totalSupply();
    token.mint(alice, 100);
    assertEq(token.totalSupply(), supplyBefore + 100);
}

// Bad - testing multiple things
function test_Mint() public {
    token.mint(alice, 100);
    assertEq(token.balanceOf(alice), 100);
    assertEq(token.totalSupply(), 100);
    // ... more assertions
}
```

### 3. Use setUp for Common Setup

```solidity
function setUp() public {
    token = new SimpleToken("Token", "TKN", 18);
    alice = makeAddr("alice");
    bob = makeAddr("bob");
    vm.deal(alice, 100 ether);
}
```

### 4. Test Edge Cases

```solidity
function test_TransferZeroAmount() public { }
function test_TransferToZeroAddress() public { }
function test_TransferMaxAmount() public { }
function test_TransferToSelf() public { }
```

### 5. Use Fuzz Tests for Properties

```solidity
// Property: balance should never exceed total supply
function testFuzz_BalanceNeverExceedsTotalSupply(address user) public view {
    assertLe(token.balanceOf(user), token.totalSupply());
}
```

### 6. Use Invariant Tests for Stateful Properties

```solidity
function invariant_TotalSupplyConsistent() public view {
    uint256 sum = 0;
    for (uint256 i = 0; i < users.length; i++) {
        sum += token.balanceOf(users[i]);
    }
    assertEq(sum, token.totalSupply());
}
```

### 7. Use Gas Snapshots

```bash
forge snapshot
```

Commit the `.gas-snapshot` file to track gas usage over time.

### 8. Test Events

```solidity
function test_EmitsTransferEvent() public {
    vm.expectEmit(true, true, false, true);
    emit Transfer(address(this), alice, 100);
    token.transfer(alice, 100);
}
```

### 9. Use Coverage Reports

```bash
forge coverage
```

Aim for high coverage, but focus on meaningful tests.

### 10. Organize Tests by Functionality

```
test/
├── BaseTest.sol
├── SimpleToken.t.sol
├── SimpleToken.invariants.t.sol
└── integration/
    └── SimpleTokenIntegration.t.sol
```

## Running Tests

```bash
# Run all tests
forge test

# Run with verbosity
forge test -vvvv

# Run specific test
forge test --match-test test_Transfer

# Run with gas report
forge test --gas-report

# Run with coverage
forge coverage

# Run fuzz tests with more runs
forge test --fuzz-runs 10000
```

## Debugging Failed Tests

```bash
# Maximum verbosity shows everything
forge test --match-test test_FailingTest -vvvvv

# Use debugger
forge debug test/MyTest.t.sol --sig "test_FailingTest()"

# Use console.log in tests
import {console} from "forge-std/console.sol";
console.log("Value:", someValue);
```

## Additional Resources

- [Foundry Book - Testing](https://book.getfoundry.sh/forge/tests)
- [Foundry Book - Cheatcodes](https://book.getfoundry.sh/cheatcodes/)
- [Foundry Book - Fuzz Testing](https://book.getfoundry.sh/forge/fuzz-testing)
- [Foundry Book - Invariant Testing](https://book.getfoundry.sh/forge/invariant-testing)
- [forge-std Documentation](https://github.com/foundry-rs/forge-std)
