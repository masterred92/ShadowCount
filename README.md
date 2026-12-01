# Shadow Count (WoW: Forever) v1.3.0

**Know when Nightfall strikes: track visible Shadow Trance and instant Shadow Bolts.**

New: `/shc historyui` opens a separate graphical view of the newest ten stored fights. Unknown values are marked `?`. Damage bars represent the tracked spell's share of observed total damage. Session averages use matched observations recorded after the update; previous totals, settings and fight history are retained. Visible counts can be incomplete under Forever's combat-data restrictions.

- Shadow-purple Nightfall alert and countdown when a Trance can be observed.
- Track observed gains and instant Shadow Bolt casts; history separates confirmed Trances from inferred instant casts.
- Configurable sound, compact mode, fade, lock, and click-through.

`/shc history` shows recent observed gains, spending and damage.

[![MasterRed](https://img.shields.io/badge/MasterRed-Play%20smarter%20%7C%20Know%20more-DB353A?labelColor=141416)](https://github.com/masterred92) ![Independent developer](https://img.shields.io/badge/Independent-Developer-E7E7EA?labelColor=141416)

**Track Nightfall and instant Shadow Bolts, then review post-combat damage.**

[Explore the MasterRed addon collection](https://github.com/masterred92)


[![Tests](https://github.com/masterred92/ShadowCount/actions/workflows/tests.yml/badge.svg)](https://github.com/masterred92/ShadowCount/actions/workflows/tests.yml) [![WoW: Forever](https://img.shields.io/badge/WoW%3A%20Forever-Interface%2016001-c8a165)](https://github.com/masterred92/ShadowCount/blob/main/ShadowCount.toc) [![License: MIT](https://img.shields.io/github/license/masterred92/ShadowCount)](https://github.com/masterred92/ShadowCount/blob/main/LICENSE)

A Nightfall counter for Warlocks. A small shadow-purple box counts the Shadow Bolts you cast instantly from a Trance and, when the game lets addons see it, shows **NIGHTFALL!** while Shadow Trance is up and counts the Trances you gain. When the fight ends it shows Shadow Bolt's damage, its share of your damage and the average per bolt, taken from the game's own damage meter.

## What it shows
- **While Shadow Trance is up (when the game shows it to addons):** `NIGHTFALL!` and a violet-white glow over the whole box. It clears when you spend it (`INSTANT SHADOW BOLT!`) or when the Trance runs out.
- **This fight:** Trances gained and instant Shadow Bolts spent; after combat, Shadow Bolt damage, share and average per bolt.
- **This session:** Trances, instant bolts, Shadow Bolt share, average per bolt and your best fight average. The **Reset session** button starts a new session (it hides during combat).
- **Share bar:** Shadow Bolt's share of your damage. While a detected Trance is up it becomes a violet-white bar that drains over the Trance's 10 seconds (`NIGHTFALL! 6.2s`), then switches back. It never counts down a Trance the game hides from addons.

## Box options
- **Idle fade** (on by default, `/shc fade`): out of combat the box rests at 35% alpha; it comes back to full in combat, under the mouse, while a Trance is up and during `/shc test`.
- **Compact mode** (off by default, `/shc compact`): a slim strip with just the headline, the instant-bolt count and the bar. Your full size is kept for when you switch back.
- **Click-through when locked** (off by default, `/shc clickthrough`): while the box is locked, clicks pass through it. The padlock can't be clicked then, so type `/shc unlock` or `/shc clickthrough` to click the box again.
- **Right-click menu** (out of combat): sound mode, sound file, idle fade, compact mode, lock, click-through, test preview, reset session and reset position. `/shc menu` opens it too.

## Where the numbers come from
WoW: Forever runs on the modern client, which gives addons **no combat log**, and every single hit's damage reaches addons as a hidden ("secret") value. Shadow Count never guesses a number:
- **Trances gained:** Shadow Trance is its own game spell (17941). In combat the game can hide buffs from addons, so Shadow Count checks at runtime whether it may read this one or sees it as a cast. If it can't, it doesn't guess: gains show as unknown, no `NIGHTFALL!` or countdown appears, and only instant bolts are counted. `/shc debug` shows which mode it's in.
- **Instant bolts:** a Shadow Bolt that goes off while the Trance is up with no cast bar. A bolt you were already casting when the Trance landed does not count.
- **Damage** comes from **Blizzard's built-in damage meter**, worked out once combat ends (all Shadow Bolt ranks together).
- If the meter has no Shadow Bolt line, the box says **"counting procs only"**. `/shc meter` lists the meter's lines for your last fight.
- No live per-hit numbers and no "biggest bolt": the game does not give single hits to addons.

Turn on the game's meter if the box shows no damage: **Options > Gameplay > Advanced > Damage Meter > Enable Damage Meter**.

## Sound
`/shc sound every` (default): the game's own dark Shadow Trance alert on every detected Nightfall. `/shc sound record`: when a fight beats your best average per bolt. `/shc sound off`.
`/shc soundfile theme|trance|shadow|curse` picks the sound and plays it once. All sounds are built into the game.

## Download
- **CurseForge:** https://www.curseforge.com/wow/addons/shadow-count. Author: [MasterRed92](https://www.curseforge.com/members/masterred92/projects).
- **Wago Addons:** https://addons.wago.io/addons/shadowcount.
- **GitHub:** [Releases](https://github.com/masterred92/ShadowCount/releases) · [Issues](https://github.com/masterred92/ShadowCount/issues)
- **More by Kenny:** [GaleCount](https://github.com/masterred92/GaleCount) · [ReckoningCheckoning](https://github.com/masterred92/ReckoningCheckoning) · [BeastMode](https://github.com/masterred92/BeastMode) · [GoldPerSpot](https://github.com/masterred92/GoldPerSpot) · [MatTooltip](https://github.com/masterred92/MatTooltip) · [PriceLog](https://github.com/masterred92/PriceLog) · [NeutralFlip](https://github.com/masterred92/NeutralFlip)

## Commands
Main command `/shc`; `/shadowcount` works too.
`/shc show` / `hide` · `lock` / `unlock` · `resetpos` · `scale 0.5-2` · `size <width> <height>` · `reset` (session) · `test` (10-second preview out of combat) · `fade` · `compact` · `clickthrough` · `menu` · `sound …` · `soundfile …` · `theme` (re-check your talents) · `meter` · `debug` · `report`

The box only appears on a Warlock. Move it by dragging; resize it with the corner grip. Both stop working while it is locked.

## Install
1. Download the zip, or clone this repo into a folder named `ShadowCount`.
2. Put the `ShadowCount` folder in `World of Warcraft\_forever_\Interface\AddOns\` (the folder next to `_retail_`; the exact name may differ).
3. Restart the game or type `/reload`, and check Shadow Count is ticked in the AddOns list.

## In-game test checklist
1. On a Warlock, the box appears below the middle of the screen, can be dragged and resized, and keeps its place after `/reload`. On other classes it stays hidden.
2. With Nightfall talented, put Corruption or Drain Life on a mob: when Shadow Trance procs and the game lets addons see it, the box glows, shows `NIGHTFALL!` and plays the alert. If `/shc debug` reports that Trances are hidden, no glow appears and only instant bolts are counted.
3. Cast Shadow Bolt during the Trance: `INSTANT SHADOW BOLT!`, the glow clears and the instant count goes up. Let one run out: the glow clears without counting.
4. After the fight: Shadow Bolt damage, share and average appear, or "counting procs only". `/shc meter` lists the meter lines.
5. **Reset session** sets the session line back to 0 and is hidden in combat.
6. Out of combat the box fades to 35% and comes back under the mouse, in combat and during `/shc test` (the bar drains for 10 seconds). `/shc fade` turns the fade off.
7. Right-click the box out of combat: the quick menu opens and each entry works. In combat it does not open.
8. `/shc compact` gives a slim strip; switching it off brings back your size. With `/shc clickthrough` on and the box locked, clicks go through it; `/shc unlock` makes it clickable again.
9. No Lua errors and no "action blocked" messages during combat.

## Licence
MIT. Written from scratch; no code copied from other addons.

## More from MasterRed

- [Gale Count](https://github.com/masterred92/GaleCount)
- [Heat Check](https://github.com/masterred92/HeatCheck)
