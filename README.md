# Space Shooter

A 2D space shooter game built with Ruby and the [Gosu](https://www.libgosu.org/) game library.

## Gameplay

Pilot a spaceship through endless waves of enemies. Destroy them before they pass you, collect power-ups, and survive as long as possible.

- Enemies deal **5% integrity damage** if they fly past you
- Enemy bullets deal **20% integrity damage** on hit
- The **combo multiplier** resets whenever you take damage or miss an enemy
- Enemy spawn rate **increases every 1 000 points** scored

## Controls

| Key | Action |
|---|---|
| Arrow Keys | Move spaceship |
| Space | Shoot |
| Enter | Start game / Restart after game over |
| Esc | Pause / Resume |
| Left Click | Menu buttons |

## Power-ups

Enemies have a 50% chance to drop a buff when destroyed.

| Power-up | Effect | Rarity |
|---|---|---|
| Heal | Restore 20% integrity (capped at 100%) | Common |
| Shield | Block the next enemy bullet | Common |
| Infinite Ammo | Auto-fire with unlimited ammo for ~5 seconds | Rare |
| Explosive Shot | Fire 5 homing missiles, each with AoE explosion (radius 350) | Rare |

## Ammo System

- Start with **10 ammo**, maximum **20**
- Ammo reloads automatically: **+1 every 2 seconds**
- When ammo hits 0, shooting is blocked (shown in red under your ship)
- Infinite Ammo power-up bypasses this limit entirely

## Scoring

| Event | Points |
|---|---|
| Destroy an enemy (normal) | +100 × (1 + combo bonus) |
| Destroy an enemy (missile) | +100 × (1 + combo bonus) |
| AoE kill from missile explosion | +100 per enemy |

The combo counter increments with each kill and resets on damage or a missed enemy.

## Requirements

- Ruby 3.x
- [Gosu gem](https://github.com/gosu/gosu)

```bash
gem install gosu
```

## Running the Game

```bash
ruby Space_shooter.rb
```

Make sure all asset files (`.png`, `.wav`, `.ttf`) are in the same directory as the script.

## Assets

| File | Purpose |
|---|---|
| `spaceship.png` | Player ship |
| `enemy.png` | Enemy ship |
| `bullet.png` | Player bullet |
| `enemy_bullet.png` | Enemy bullet |
| `missile.png` | Explosive missile |
| `explosion.png` | Small explosion (3-frame sprite sheet) |
| `explosion_big.png` | Large AoE explosion (5-frame sprite sheet) |
| `shield_effect.png` | Shield visual around player |
| `heal.png` / `shield.png` / `infinite_ammo.png` / `explosive_shot.png` | Power-up icons |
| `background.png` | Scrolling space background |
| `background_music.wav` | Background music (loops during gameplay) |
| `shoot.wav` / `missile.wav` / `explosion.wav` / `explosion_big.wav` | Combat sounds |
| `heal.wav` / `shield.wav` / `damage.wav` / `shield_block.wav` | Effect sounds |
| `Audiowide-Regular.ttf` | UI font |
