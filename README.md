# PawnDynamic

**Author:** Behmen  
**Version:** `2.1.0` (Stable Release)  
**Target Client:** World of Warcraft: Classic Forever (Interface `16001`)  
**License:** MIT License (100% clean-room Lua, no XML)

**PawnDynamic** is a modern, dynamic gear evaluation, cap engine, and BiS planning addon suite for **WoW Classic Forever**. It combines classic Pawn-style profile management, Pawn-v1 import/export, and account-wide backup/sync with an automatic delta-based cap engine, equipment-set & dual-spec snapshots, a Stat Priority Generator, a dedicated Enchant Advisor, an interactive 17-slot BiS Planner + floating Checklist, and the bundled `LoadOnDemand` **`PawnDynamic_Data`** database module.

> **Localization Status (`v2.1.0`):** `enUS` and `deDE` are verified in-game. Eight additional client locales (`frFR`, `esES`, `itIT`, `ptBR`, `ruRU`, `koKR`, `zhCN`, `zhTW`) are included (`537 / 537` keys, `ParityErrors=0`) and welcome community refinement via `/pd dump`.

---

## Features
* **Automatic Dynamic Cap Engine:** Level- and target-scaled (`+0`, `+2`, `+3`) delta evaluation for Hit (incl. Dual-Wield & Hybrid Hit Mode), Spell Hit (`17%` boss cap on Forever), Defense (`Level × 5 + 125/135/140`), Expertise (`6.5%` / `14%`), Armor (`75%` DR with Forever `15` HP/Stamina tuning), Avoidance (`Uncrushable`), Haste (`50%` GCD), Magic Resistances (`(Level + Offset) × 5` + optional `+60` Raid Buff offset), optional `< 60` percentage stat scaling, and optional per-profile *Spirit*, *Spell Damage*, and *Healing* targets.
* **Pairwise Weapon, Set-Bonus & Multi-Slot Comparison:** Evaluates `2H` vs. `1H + Shield/Off-Hand` (including bag partner matching), Dual-Wield MH/OH pairing with real Dual-Wield checks and a per-profile **Disable Dual-Wield** toggle (default on for tank profiles), two-line `MH → OH` swap tooltips, live set-bonus activation/loss deltas, flat `+X Weapon Damage` scaling on non-weapon slots (by weapon/Druid-form speed), `Unique` / `Unique-Equipped` duplicate guards, pure profession tool exclusion, temporarily higher-level/untrained items, and zero-score upgrades.
* **Stat Priority Generator:** Turns plain priority lists (with drag-and-drop reordering, optional *Show all class stats* toggle, and context-aware persistence) into item-budget-normalized weights with explicit primary-attribute synergies and background weapon synergies (`MELEE_HIT`, `RANGED_HIT`, `WEAPON_SKILL`, `OFFHAND_DPS`).
* **Equipment Set & Dual-Spec Snapshot Mode:** Separate dropdowns per profile bind any scale to a saved WoW Equipment Set (`C_EquipmentSet`) and Talent Spec (`Spec 1` / `Spec 2`), automatically snapshotting out-of-combat stats and freezing them when switching specs or gear.
* **Dedicated Enchant Advisor (Tab 5):** Cap-Delta ranked recommendations across 14 slots (including Neck, Off-Hand Frill, Leatherworking Armor Kits, Forever/Trade Consortium enchants, combat utility enchants, and localized origins).
* **Interactive BiS Planner, Checklists & `PawnDynamic_Data` (`LoadOnDemand`):** 17-slot Paperdoll planner with named profiles, **BiS profile import/export** (`PawnDynamicBiS: v1`), slot-anchored Picker (with main-window edge Auto-Shift), 7 category filters (including *Vendor*), Unique/Partner-Slot protection, Low-Level cap guard, Health & Mana / Primary-Stat / Set-Bonus simulation, auto-derived recipes, floating resizable **BiS Checklist** (`/pd checklist`) with instance/source ranking (`Sort: A-Z` / `Sort: Open`), optional **BiS drop & loot-roll alerts** (with sound toggle), and a lightweight tooltip index (`bisTooltipIndex`) covering items and crafted recipe outputs (AH, vendors, bags, chat) without loading `PawnDynamic_Data`.
* **Talent & Buff Tracking:** Language-independent `C_Traits` / `C_ClassTalents` parsing (all 6 magic crit schools + `ResolveSpecKey` fallback for custom profiles) and `UNIT_AURA` / `UPDATE_SHAPESHIFT_FORM` live updates with strict double-count protection.
* **Multi-Language Tooltip Parsing & Backup/Sync:** Reads item tooltips across all 10 supported client languages, detects `Unique` / `Unique-Equipped` items, supports hardened Pawn-v1 import/export and `( PawnDynamicBackup: v1: ... )` account-wide profile sync.
* **8-Tab UI & Bag/Quest Integration:** Native Lua ElvUI-style 8-tab interface (`1180×740`), side-by-side item compare, tooltip scoring, quest reward markers, and bag arrows for Blizzard Bags, Bagnon, Baganator, ElvUI, BetterBags, EllesmereUI, and GudaBags.
* **Secret-Value Safe:** Full `Plain()` wrapper (`issecretvalue`) and `pcall`-guarded callbacks for zero combat Lua errors on Build `16001`.

## Screenshots

### Caps & Dynamics
![Caps & Dynamics](imgs/caps.png)

### Stat Priority Generator
![Stat Priority Generator](imgs/Generator.png)

### Item Tooltip
![Item Tooltip](imgs/item.png)

### Profiles & Weights
![Profiles](imgs/profil.png)
![Weights](imgs/weight.png)

### Direct Compare, Options & About
![Compare](imgs/compare.png)
![Options](imgs/options.png)
![About](imgs/about.png)

---

## Installation
1. Download the latest release ZIP (`PawnDynamic-v2.1.0.zip`) from **[CurseForge](https://www.curseforge.com/wow/addons/pawndynamic)** or **[GitHub Releases](https://github.com/Behmen-hub/PawnDynamic/releases)** *(do not download the raw source repository)*.
2. Extract **both** folders (`PawnDynamic` and `PawnDynamic_Data`) directly into your AddOns directory:
   * `...\World of Warcraft\_forever_\Interface\AddOns\PawnDynamic`
   * `...\World of Warcraft\_forever_\Interface\AddOns\PawnDynamic_Data` *(LoadOnDemand database module required only when opening the BiS Planner or Checklist)*
3. Launch the game and type `/pd` (or `/pd bis` / `/pd checklist`) to open the interface.

---

## Slash Commands
| Command | Description |
| :--- | :--- |
| `/pd` / `/pawndynamic` | Opens the PawnDynamic UI |
| `/pd bis` | Opens the BiS / Gear Planner tab |
| `/pd checklist` | Toggles the floating BiS Checklist window |
| `/pd status` | Prints current target mode, resolved caps, and session error count |
| `/pd specdump` | Inspects Equipment Sets, active Spec, and Snapshot bindings |
| `/pd dump` | Dumps parsed tooltip data for the hovered/linked item (helpful for locale reports) |
| `/pd scan` | Forces a full equipped/bag rescan |
| `/pd refresh` | Invalidates caches and refreshes UI/tooltips |
| `/pd debug` | Toggles debug logging |

---

## Contributing & Bug Reports
* **Missing translations or stat phrases:** Hover an affected item, run `/pd dump`, and paste the output into a GitHub Issue.
* **Class/spec cap edge cases:** Include the output of `/pd status` along with your class, spec, and active profile.

---

## Changelog
See [`changelog.md`](changelog.md) for the full version history.