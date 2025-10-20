# Dragon's Hoard Treasure Hunt

An epic smart contract system for legendary quests and treasure distribution on the Stacks blockchain.

## Overview

The Dragon's Hoard Treasure Hunt is a mythical platform where brave warriors pay tribute to embark on quests, and through ancient magic, one legendary champion claims the dragon's treasure hoard. The Dragon Lord oversees all adventures and battles.

## Features

- **Cave Management**: Open and seal the dragon's cave for treasure hunts
- **Quest System**: Warriors can embark on multiple quests (up to configurable limit)
- **Champion Selection**: Ancient algorithms determine the legendary victor
- **Hoard Distribution**: Champions claim their hard-earned bounty
- **Dragon's Tribute**: 5% tribute to the Dragon Lord
- **Gold Refunds**: Failed quests allow warriors to reclaim their gold

## Key Functions

### For the Dragon Lord

- `summon-quest`: Initialize a new treasure hunt
- `crown-champion`: Execute ancient selection of the legendary champion
- `collect-dragon-tribute`: Gather dragon's share after hoard distribution
- `seal-cave`: Close quest if minimum warriors not reached

### For Warriors

- `embark-on-quest`: Pay tribute to join the treasure hunt
- `claim-legendary-hoard`: Champion claims their dragon's treasure
- `reclaim-warrior-tribute`: Recover tribute if quest is cancelled

### Read-Only Functions

- `get-tribute-cost`: Current tribute amount per quest
- `get-quest-status`: Complete quest information
- `get-warrior-quests`: Check warrior's quest count
- `get-legendary-champion`: View the crowned champion (post-battle)
- `get-hoard-status`: Check if treasure has been claimed

## Configuration Parameters

- **Tribute Amount**: STX cost per quest
- **Battle Duration**: Blocks until final battle
- **Minimum Warriors**: Required participants for valid quest
- **Maximum Quests**: Per-warrior quest limit
- **Dragon Tribute Rate**: Fixed at 5%

## Security Features

- Only Dragon Lord can manage cave operations
- Time-locked champion crowning
- Single hoard claim per quest
- Protected refund mechanism
- Minimum participant enforcement

## Use Cases

- Fantasy-themed community engagement
- Gamified fundraising campaigns
- Transparent reward distribution
- Guild/community treasury building

## Technical Details

- Written in Clarity for Stacks blockchain
- Deterministic champion selection
- Optimized gas usage
- Zero external dependencies
- Fully transparent on-chain logic

## Installation

Deploy to Stacks blockchain using Clarinet or your preferred deployment method.

