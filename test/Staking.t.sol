// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "forge-std/Test.sol";
import "../src/Staking.sol";

contract StakingTest is Test {
    Staking staking;
    address owner;
    address user1;
    address user2;

    uint256 constant REWARD_RATE = 1e14;
    uint256 constant MIN_STAKE = 0.1 ether;

    function setUp() public {
        owner = address(this);
        user1 = address(0x1234);
        user2 = address(0x5678);
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
        staking = new Staking(REWARD_RATE, MIN_STAKE);
        vm.deal(address(staking), 100 ether);
    }

    function testInitialState() public view {
        assertEq(staking.owner(), owner);
        assertEq(staking.rewardRatePerSecond(), REWARD_RATE);
        assertEq(staking.minStakeAmount(), MIN_STAKE);
        assertEq(staking.totalStaked(), 0);
    }

    function testStake() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        assertEq(staking.totalStaked(), 1 ether);
        (uint256 amount,, bool active) = staking.getStake(user1);
        assertEq(amount, 1 ether);
        assertTrue(active);
    }

    function testCannotStakeBelowMinimum() public {
        vm.prank(user1);
        vm.expectRevert("Below minimum stake");
        staking.stake{value: 0.01 ether}();
    }

    function testCannotStakeTwice() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        vm.prank(user1);
        vm.expectRevert("Already staking");
        staking.stake{value: 1 ether}();
    }

    function testCalculateReward() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        vm.warp(block.timestamp + 1000);
        uint256 reward = staking.calculateReward(user1);
        assertGt(reward, 0);
    }

    function testClaimReward() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        vm.warp(block.timestamp + 1000);
        uint256 balanceBefore = user1.balance;
        vm.prank(user1);
        staking.claimReward();
        assertGt(user1.balance, balanceBefore);
    }

    function testUnstake() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        vm.warp(block.timestamp + 1000);
        uint256 balanceBefore = user1.balance;
        vm.prank(user1);
        staking.unstake();
        assertGt(user1.balance, balanceBefore);
        assertEq(staking.totalStaked(), 0);
        (,, bool active) = staking.getStake(user1);
        assertFalse(active);
    }

    function testCannotUnstakeWithoutStake() public {
        vm.prank(user1);
        vm.expectRevert("No active stake");
        staking.unstake();
    }

    function testSetRewardRate() public {
        staking.setRewardRate(2e14);
        assertEq(staking.rewardRatePerSecond(), 2e14);
    }

    function testOnlyOwnerCanSetRewardRate() public {
        vm.prank(user1);
        vm.expectRevert("Only owner");
        staking.setRewardRate(2e14);
    }

    function testStakedEvent() public {
        vm.expectEmit(true, true, true, true);
        emit Staking.Staked(user1, 1 ether);
        vm.prank(user1);
        staking.stake{value: 1 ether}();
    }

    function testMultipleUsersStake() public {
        vm.prank(user1);
        staking.stake{value: 1 ether}();
        vm.prank(user2);
        staking.stake{value: 2 ether}();
        assertEq(staking.totalStaked(), 3 ether);
    }
}
