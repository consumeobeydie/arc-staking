# Staking - Arc Testnet

A staking smart contract deployed on Arc Testnet using Foundry. Stake native tokens and earn time-based rewards.

## Contract Details

- **Network:** Arc Testnet
- **Contract Address:** 0xaDD109D81eBb3B59b58e4fb3d78bb9497917193d
- **Deployer:** 0x54b4B44749a95070560509B6Ec0be501665CcF63
- **Transaction Hash:** 0xeb6dd3888beac1aba0bcdd4f43b081b58c66e26518ba962c8e3254b1132fdb79
- **Reward Rate:** 1e14 per second
- **Minimum Stake:** 0.1 ETH

## Features

- Stake native tokens with minimum amount enforcement
- Time-based reward calculation
- Claim rewards without unstaking
- Unstake with automatic reward payout
- Configurable reward rate by owner
- Multiple users can stake simultaneously
- Built with Foundry and Solidity ^0.8.30

## Getting Started

```bash
forge install
forge test
forge build
```

## Explorer

[View on Arc Testnet Explorer](https://testnet.arcscan.app/address/0xaDD109D81eBb3B59b58e4fb3d78bb9497917193d)
