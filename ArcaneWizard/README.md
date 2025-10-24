# Arcane Wizard Dueling Arena 

A mystical combat tournament system on the Stacks blockchain where powerful wizards engage in magical duels to claim the title of Grand Wizard and master the arcane arts.

## Overview

The Arcane Wizard Dueling Arena brings magical combat to the blockchain. Wizards stake mana (STX tokens) to participate in tournament cycles, casting spells and competing for supremacy. One Grand Wizard emerges victorious from each cycle, claiming the accumulated mana reserve.

## Key Features

- **Tournament Cycles**: Recurring wizard dueling events
- **Mana Reserve**: All spell costs accumulate into prize pool
- **Mystical Selection**: Grand Wizard chosen through arcane calculations
- **Council Tax**: 5% supports the Mage Council
- **Victory Annals**: Eternal record of all Grand Wizards

## Contract Details

### Constants

- **Spell Casting Cost**: 1 STX (1,000,000 micro-STX)
- **Min Wizards**: 2 duelists required
- **Max Wizards**: 100 wizards per tournament
- **Council Tax**: 5% of mana reserve

### Primary Spells (Functions)

#### `open-dueling-tower`
Initiates a new tournament cycle (Arch-Mage only)

#### `enter-dueling-tournament`
Join the mystical combat by paying spell cost

#### `proclaim-grand-wizard`
Concludes the tournament and anoints the victor

#### `archmage-conclude-duel`
Allows Arch-Mage to manually end the cycle

### Divination Functions (Read-Only)

- `get-tournament-state`: Current cycle status and details
- `get-current-duelists`: All wizards in the tournament
- `has-wizard-joined`: Verify wizard enrollment
- `get-victory-annals`: Historical tournament records

## Tournament Process

1. Arch-Mage opens the dueling tower
2. Wizards enter by casting mana into the reserve
3. Tournament progresses to minimum or maximum capacity
4. Grand Wizard proclaimed when conditions satisfied
5. Victor receives mana bounty minus council tax

## Arcane Selection Algorithm

The Grand Wizard is determined through mystical calculations combining:
- Spell casting moment (block timestamp)
- Mystical energy fluctuations (block height)
- Total mana concentration (reserve size)

These elements create unpredictable yet transparent results sealed in the blockchain.

## Protective Wards (Security)

- Arch-Mage exclusive command spells
- Anti-duplication enchantments
- Tower capacity constraints
- Emergency sealing protocols
- Secure mana extraction procedures

## Tower States

- **Sealed**: Awaiting next tournament
- **Open**: Accepting wizard challengers
- **Dueling**: Combat in progress
- **Emergency Sealed**: Arch-Mage intervention

## Deployment Ritual

Deploy using Clarinet tools:

```bash
# Validate the contract runes
clarinet check

# Test the magical functions
clarinet test

# Deploy to the blockchain realm
clarinet deploy arcane-wizard-dueling-arena
```

## Testing the Spells

```bash
# Invoke test suite
clarinet test

# Local testnet conjuring
clarinet integrate
```

## Magical Specifications

- **Grimoire**: Clarity Smart Contract Language
- **Realm**: Stacks Blockchain
- **Currency**: STX (Mana)
- **Version**: 1.0.0
- **Security**: Battle-tested enchantments

## Future Enchantments

- Elemental specialization tournaments
- Team-based wizard battles
- Spell combination mechanics
- Legendary wizard NFT badges
- Cross-realm competitions

## Contributing to the Arcane

We welcome fellow mages to contribute:
1. Fork the spellbook repository
2. Craft your enhancement branch
3. Submit your arcane pull request

## Ancient License

MIT License - Magic flows freely

## Summoning Support

Encounter a hex? Need guidance?
- Open an issue scroll
- Contact the Mage Council
- Visit our tower sanctuary

## Mage Council

The council oversees:
- Tournament fairness
- Contract security
- Community governance
- Emergency interventions

---
