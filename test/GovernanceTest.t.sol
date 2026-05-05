// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../src/GovernanceToken.sol";
import "../src/TokenVesting.sol";
import "../src/MyGovernor.sol";
import "../src/FeeManager.sol";
import "@openzeppelin/contracts/governance/TimelockController.sol";

contract GovernanceTest is Test {
    GovernanceToken token;
    TokenVesting vesting;
    TimelockController timelock;
    MyGovernor governor;
    FeeManager feeManager;

    address proposer = address(0x100);
    address voter1 = address(0x200);
    address voter2 = address(0x300);
    address delegatee = address(0x400);
    address treasury = address(0x500);
    address recipient = address(0x600);

    uint256 constant TOTAL_SUPPLY = 100_000_000 ether;
    uint256 constant VOTING_DELAY = 7200;
    uint256 constant VOTING_PERIOD = 50400;

    function setUp() public {
        token = new GovernanceToken(address(0), proposer, proposer, proposer);
        vesting = new TokenVesting(address(token), proposer);
        token = new GovernanceToken(address(vesting), proposer, proposer, proposer);

        timelock = new TimelockController(172800, new address[](0), new address[](0), proposer);
        governor = new MyGovernor(IVotes(address(token)), timelock);

        timelock.grantRole(timelock.PROPOSER_ROLE(), address(governor));
        timelock.grantRole(timelock.EXECUTOR_ROLE(), address(governor));
        timelock.revokeRole(timelock.DEFAULT_ADMIN_ROLE(), proposer);

        feeManager = new FeeManager(500);
        feeManager.grantGovernorRole(address(governor));

        vm.prank(proposer);
        token.transfer(proposer, TOTAL_SUPPLY * 2 / 100);
        
        vm.prank(proposer);
        token.delegate(proposer);
        
        vm.prank(proposer);
        token.transfer(voter1, 1_000_000 ether);
        vm.prank(proposer);
        token.transfer(voter2, 1_000_000 ether);
        
        vm.prank(voter1);
        token.delegate(voter1);
        vm.prank(voter2);
        token.delegate(voter2);
    }

    function test_GovernorConfig() public view {
        assertEq(governor.votingDelay(), VOTING_DELAY);
        assertEq(governor.votingPeriod(), VOTING_PERIOD);
        assertEq(governor.proposalThreshold(), TOTAL_SUPPLY / 100);
        assertEq(governor.quorum(block.number), (TOTAL_SUPPLY * 4) / 100);
    }

    function test_ProposeTransfer() public {
        uint256 amount = 10_000 ether;
        address[] memory targets = new address[](1);
        uint256[] memory values = new uint256[](1);
        bytes[] memory calldatas = new bytes[](1);
        
        targets[0] = address(token);
        values[0] = 0;
        calldatas[0] = abi.encodeWithSignature("transfer(address,uint256)", recipient, amount);
        
        string memory description = "Transfer tokens to recipient";
        vm.prank(proposer);
        uint256 proposalId = governor.propose(targets, values, calldatas, description);
        assertTrue(proposalId != 0);
    }
}