// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

contract Staking {
    address public owner;
    uint256 public rewardRatePerSecond;
    uint256 public totalStaked;
    uint256 public minStakeAmount;

    struct Stake {
        uint256 amount;
        uint256 stakedAt;
        uint256 lastClaimedAt;
        bool active;
    }

    mapping(address => Stake) public stakes;

    event Staked(address indexed user, uint256 amount);
    event Unstaked(address indexed user, uint256 amount);
    event RewardClaimed(address indexed user, uint256 reward);
    event RewardRateUpdated(uint256 newRate);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier hasActiveStake() {
        require(stakes[msg.sender].active, "No active stake");
        _;
    }

    constructor(uint256 _rewardRatePerSecond, uint256 _minStakeAmount) {
        owner = msg.sender;
        rewardRatePerSecond = _rewardRatePerSecond;
        minStakeAmount = _minStakeAmount;
        totalStaked = 0;
    }

    receive() external payable {}

    function stake() public payable {
        require(msg.value >= minStakeAmount, "Below minimum stake");
        require(!stakes[msg.sender].active, "Already staking");

        stakes[msg.sender] = Stake({
            amount: msg.value,
            stakedAt: block.timestamp,
            lastClaimedAt: block.timestamp,
            active: true
        });

        totalStaked += msg.value;
        emit Staked(msg.sender, msg.value);
    }

    function calculateReward(address user) public view returns (uint256) {
        Stake memory s = stakes[user];
        if (!s.active) return 0;
        uint256 duration = block.timestamp - s.lastClaimedAt;
        return (s.amount * rewardRatePerSecond * duration) / 1e18;
    }

    function claimReward() public hasActiveStake {
        uint256 reward = calculateReward(msg.sender);
        require(reward > 0, "No reward to claim");
        require(address(this).balance >= reward, "Insufficient contract balance");

        stakes[msg.sender].lastClaimedAt = block.timestamp;
        payable(msg.sender).transfer(reward);
        emit RewardClaimed(msg.sender, reward);
    }

    function unstake() public hasActiveStake {
        uint256 reward = calculateReward(msg.sender);
        uint256 amount = stakes[msg.sender].amount;

        stakes[msg.sender].active = false;
        stakes[msg.sender].amount = 0;
        totalStaked -= amount;

        uint256 total = amount + reward;
        require(address(this).balance >= total, "Insufficient contract balance");

        payable(msg.sender).transfer(total);
        emit Unstaked(msg.sender, amount);
        if (reward > 0) emit RewardClaimed(msg.sender, reward);
    }

    function setRewardRate(uint256 _rewardRatePerSecond) public onlyOwner {
        rewardRatePerSecond = _rewardRatePerSecond;
        emit RewardRateUpdated(_rewardRatePerSecond);
    }

    function fundContract() public payable onlyOwner {}

    function getStake(address user) public view returns (uint256 amount, uint256 stakedAt, bool active) {
        Stake memory s = stakes[user];
        return (s.amount, s.stakedAt, s.active);
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
