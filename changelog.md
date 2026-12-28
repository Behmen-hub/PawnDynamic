# Changelog

All notable changes to **PawnDynamic** (World of Warcraft: Classic Forever, Interface `16001`) are documented in this file.

---

## [2.1.0] - 2026-12-28
### Added
* **Live Set Bonus Evaluation in Tooltips & Upgrades (`Upgrades.lua`, `Tooltip.lua`, `Caps.lua`):** Evaluates whether equipping an item activates a new set bonus or replacing an equipped piece (or pair for 2H swaps) loses an active bonus, applying the resulting stat delta directly into upgrade percentages and annotating tooltips when set thresholds change.
* **Extended Bag Addon Integration (`Bags.lua`):** Added defensive, `pcall`-guarded upgrade-arrow hooks for **ElvUI**, **BetterBags**, **EllesmereUI**, and **GudaBags** alongside existing Blizzard Bags, Bagnon, Baganator, DialogueUI, Trainer, and Loot Roll integrations.
* **Recipe Output Evaluation in Tooltips (`Parser.lua`, `Tooltip.lua`):** Scores crafted item outputs directly when hovering recipes across the Auction House, vendors, bags, and chat links without loading `PawnDynamic_Data`.
* **BiS Profile Import & Export (`ImportExport.lua`, `BiSPlanner.lua`, `UI.lua`):** Share full BiS profiles via compact `( PawnDynamicBiS: v1: ... )` strings including planned items, enchants, and manually tracked recipes, with class/ID validation and collision-safe profile naming (`(2)` suffix).
* **BiS Checklist Instance / Source Ranking (`Checklist.lua`, `BiSPlanner.lua`, `Core.lua`):** Added a persistent `Sort: A-Z` / `Sort: Open` toggle so dungeons, raids, vendors, and factions with the most missing items appear first.
* **Optional BiS Drop & Loot-Roll Alert (`Core.lua`, `UI.lua`, `BiSPlanner.lua`, `Bags.lua`):** Highlights looted or rolled items that are still marked `Open` in any of your BiS profiles using the lightweight `bisTooltipIndex` (no `PawnDynamic_Data` load required), complete with chat/screen/roll-frame indicators and a sound toggle in *Options*.
* **Flat `+X Weapon Damage` Evaluation on Non-Weapon Slots (`Parser.lua`, `Locale.lua`, all 10 `Locales\*.lua`, `Caps.lua`):** Scores flat bonus weapon damage on rings, trinkets, and other non-weapon slots by scaling it with equipped main-hand weapon speed (or Druid Cat `1.0s` / Bear `2.5s` form speed).
* **Per-Profile `Disable Dual-Wield` Option & Two-Line `MH → OH` Tooltips (`Scales.lua`, `PrioGenerator.lua`, `ImportExport.lua`, `UI.lua`, `Upgrades.lua`, `Tooltip.lua`, all 10 `Locales\*.lua`):** Added a toggleable *Disable Dual-Wield* checkbox in the *Weights* tab (enabled by default for tank profiles to protect shields; preserved across copy and import/export) and improved true Dual-Wield swap notes into a clean two-line `MH → OH` display.

### Fixed
* **Unique-Equipped Item Guard in Live Comparisons (`Upgrades.lua`):** Added `SameItemID` and `isUnique` checks across dual slots (rings, trinkets, weapons, and `BestPartner`) so duplicate Unique items already equipped are no longer falsely suggested as upgrades.
* **Pure Profession Tool Exclusion (`Parser.lua`, `Upgrades.lua`):** Excluded pure gathering/crafting tools (fishing poles, mining picks, blacksmith hammers, spanners, skinning knives) from upgrade scoring while preserving combat weapons that carry profession bonuses.

### Changed
* **WoW Classic Forever Item Database (`PawnDynamic_Data`):** Updated item metadata (Item `#14867`; `963` verified entries total).
* Synchronized all 10 client localizations (`537 / 537` keys, `ParityErrors=0`).
* Updated addon metadata version uniformly to `2.1.0` across `PawnDynamic.toc`, `PawnDynamic_Data.toc`, and `Core.lua`.

---

## [2.0.2] - 2026-12-16
### Fixed
* **BiS Planner & Tooltip Parser – Reliable Set Bonus Refresh on Cold Client Cache (`Parser.lua`, `BiSPlanner.lua`, `UI.lua`):** Added automatic cache invalidation in `Parser.lua` (`cachedItemIDs` tracking + `GET_ITEM_INFO_RECEIVED` and `ITEM_DATA_LOAD_RESULT` handlers), staggered set re-hydration retries (`0.5s` / `1.5s` / `3.0s`) alongside `ITEM_DATA_LOAD_RESULT` handling in `BiSPlanner.lua`, and proactive active-profile hydration (`RequestActiveProfileHydration`) when opening/refreshing the BiS Planner tab in `UI.lua` so set bonuses and simulated caps update live without requiring a manual `/pd refresh`.

### Changed
* **WoW Classic Forever Item Database (`PawnDynamic_Data`):** Updated item metadata (`iLvl`, quality, minimum level) across `Data_Dungeons.lua`, `Data_Raids.lua`, `Data_Quests_World.lua`, and `Data_Vendors_PvP.lua` (`962` updated entries).
* Updated addon metadata version uniformly to `2.0.2` across `PawnDynamic.toc`, `PawnDynamic_Data.toc`, and `Core.lua`.

---

## [2.0.1] - 2026-12-14
### Fixed
* **BiS Planner & Tooltip Parser – Set Bonus Detection & Async Re-Hydration (`Parser.lua`, `BiSPlanner.lua`, `UI.lua`, `Locale.lua`, all 10 `Locales\*.lua`):**
  * **`Parser.lua`:** Read `setID` (16th return value of `GetItemInfo`) with `C_Item.GetItemSetInfo` / `GetItemSetInfo` name fallback, added automatic `GameTooltip:SetHyperlink` (`forceScan = true`) fallback when a set item's tooltip lacks parsed set bonuses, prevented permanent caching of incomplete set items (`setPending = true`), added full cross-link-variant cache invalidation (`Parser:InvalidateItem`), split multi-line `C_TooltipInfo` strings (`\n`), hardened language-independent `MatchSetBonus` matching before `SKIP_PREFIX`, and cleaned up duplicate `(N) Set:` prefixes in `/pd debug`.
  * **`BiSPlanner.lua`:** Added automatic delayed set re-hydration (`ScheduleSetRehydrate`, max 4 retries at `0.4s`) and `GET_ITEM_INFO_RECEIVED` parser cache invalidation, switched set grouping in Pass 1 & Pass 2 of `SimulateProfileStats` primarily to `setID` (`GetSetGroupKey`, with `setName` fallback), and compacted identical all-school resistance set bonuses in `BuildSetBonusSummaryText`.
  * **`Locales\*.lua` & `UI.lua`:** Hardened `WORDS.setBonus` patterns across all 10 client locales (`Set (N): ...`, full-width punctuation normalization), added German resistance phrasing mappings (`allen widerstandsarten` / `alle widerstände` / `allen widerständen` for `+5 zu allen Widerstandsarten.`), and fixed threshold display under `ATTRIBUTES & SET BONUSES` in the BiS Planner center panel.

### Changed
* Updated addon metadata version to `2.0.1` across `PawnDynamic.toc`, `PawnDynamic_Data.toc`, and `Core.lua`.

---

## [2.0.0] - 2026-12-14
### Added
* **BiS / Gear Planner (`BiSPlanner.lua`, `UI.lua`):** Full 17-slot Paperdoll planner (without 3D model) supporting multiple named BiS profiles per character (create, duplicate, rename, delete via localized confirmation keyword), live planned stats & cap simulation from naked character baseline + planned BiS gear/enchants/set bonuses (Health `15 HP/Sta`, Mana `15 Mana/Int`, Agility/Intellect crit & dodge scaling), role-based Cap-Priority highlighting (`glow`), slot-anchored Item & Enchant Picker (`PickerArrow.tga` with automatic main-window Auto-Shift at screen edges), 7 source category filters (including `Vendor` for Pix Xizzix & event vendors), live text search, quick actions (*Use equipped item*, *Clear slot*, *Paste link*), 1:n auto-derived + manual required recipes sub-tab, and a compact SavedVariables Tooltip Index (`bisTooltipIndex`) for item/recipe/boss tooltips without loading `PawnDynamic_Data`.
* **Bundled `LoadOnDemand` Database Module (`PawnDynamic_Data`):** Separate MIT clean-room `LoadOnDemand` sub-addon (`## LoadOnDemand: 1`) shipped alongside `PawnDynamic` inside the same ZIP package across 5 category files (`Data_Dungeons.lua`, `Data_Raids.lua`, `Data_Quests_World.lua`, `Data_Vendors_PvP.lua`, `Data_Crafting.lua`). Populated via `wago.tools` DB2 metadata (`ItemSparse.csv`, `Item.csv` for Build `1.60.1`) and verified client scan cache (`ItemScanner.lua`), covering WoW Classic Forever dungeons & active raids (Onyxia's Lair, Mount Hyjal, Barrow Deeps), Trade Consortium (*Powderfuse Trading Co.*) recipes, Pix Xizzix (`VENDOR`), T0.5/Forever items, and `22331` (*Band of the Steadfast Hero*, Scholomance / Kormok). Inactive Classic raids remain cleanly gated via `Enchants.ACTIVE_SOURCES`.
* **Floating Resizable BiS Checklist (`Checklist.lua`, `/pd checklist`):** Standalone movable window resizable via bottom-right drag grip (persisted per character) with source/slot grouping, filter tabs (*All*, *Open*, *Equipment*, *Recipes*), real-time `Equipped` / `Known` / `Bag` / `Open` status badges, and live updates on bag, bank, equipment, talent, and spell/profession events.
* **Dedicated Enchant Advisor Tab (`Enchants.lua`, `UI.lua`):** Promoted from modal to Tab 5 (**Enchants**) across 14 enchantable slots (including `NECK` and `OFFHAND` / `INVTYPE_HOLDABLE` frills), 8-column 2-row slot filter grid, two-row readable layout, Leatherworking Armor Kits (`CHEST`, `LEGS`, `HANDS`, `FEET`), Forever & faction enchants (`FOREVER_NEW` / Trade Consortium / Barkskin Burrow), `ACTIVE_SOURCES` gating, combat utility enchants (`isUtility = true` such as *Subtlety*, *Minor Speed*, *Thorium Shield Spike*), and fully localized origins across all 10 client locales.
* **Equipment-Set & Dual-Spec Snapshot Mode (`Scales.lua`, `Caps.lua`, `Talents.lua`, `UI.lua`, `/pd specdump`):** Bind any profile independently to a saved WoW Equipment Set and Talent Spec (`Spec 1` / `Spec 2`) via two separate dropdowns, automatically capturing out-of-combat snapshots while active and freezing them cleanly when switching specs/sets (with direct UI refresh confirmation and outdated-level indicator).
* **Account-Wide Backup & Sync Export (`ImportExport.lua`, `UI.lua`):** Bulk export and fault-tolerant import of all custom account profiles using `( PawnDynamicBackup: v1: ... )` without overwriting existing profiles silently.
* **Expanded 8-Tab UI (`1180×740`):** Added **Enchants** and **BiS Planner** tabs while keeping **Scale**, **Weights**, **Caps & Dynamics**, **Compare**, **Options**, and **Getting started / About**.

### Changed
* **First Stable Full Release (`2.0.0`):** Graduated from beta status (`1.2.5-beta` → `2.0.0`) across `PawnDynamic.toc`, `PawnDynamic_Data.toc`, and `Core.lua`.
* Expanded and synchronized all 10 client localizations (`516 / 516` keys, `ParityErrors=0`).
* **BiS Planner UX Refinements (`UI.lua`):** Added dedicated `HEALTH & MANA` card at the bottom of the center panel, displayed `Agility` and `Spirit` in `ATTRIBUTES & SET BONUSES`, hid `Melee Crit` / `Melee DPS` on Caster/Healer profiles, auto-hid the Level-60 target selector once at level 60 (`sim.actualLevel >= 60`), localized Tab 4 Compare slot names via `GetLocalizedEquipLoc`, aligned Tab 8 Spell Hit Boss cap (`17%` for Classic Forever), and removed internal `/pd scanitems` from the public `/pd help` output.
* **Performance & Throttling:** Replaced full `Parser:Wipe()` at `> 900` cached items with partial 200-entry FIFO eviction (`Parser.lua`), added a `0.25s` `UNIT_AURA` debounce in `Core.lua`, and optimized `Bags.lua` quest choice evaluation ($O(n)$) with debounced item-load retries for loot rolls, trainers, and DialogueUI.

### Fixed
* **Critical Runtime & Talent Fixes:** Added forward declaration `local SanitizeStatsForSim` in `BiSPlanner.lua` to prevent `nil` crashes on Caster/Healer profiles with optional targets; added `Talents:ResolveSpecKey(scale)` fallback to active primary tree when custom/generator profiles have `scale.specKey == nil`; expanded Warlock `SUPPRESSION` offset across all 3 specs; added `SetBackdropBorderColor` fallback in `Tooltip:ResetTooltipBorder`.
* **Unique, Dual-Wield & Level-Sort Guards:** Added `isUnique` tooltip parsing across all 10 locales, enforced partner-slot duplicate blocking (`Finger 1/2`, `Trinket 1/2`, `Main Hand/Off Hand`) and Dual-Wield weapon validation in `BiSPlanner.lua` plus visual `[Unique]` / dimmed click-guard indicators in the Picker, and added level/EP corridor protection (`minCapLvl`, `0.65 * topEP`) so low-level hit items never outrank level-60 BiS items.
* **Math, Enchant & Engine Corrections:** Read `GetSpellCritChance` across all 6 magic schools (`2..7`) in `Caps.lua`, added Hit/Expertise cap-aware scaling for `WEAPON_SKILL`, passed `hand = "off"` for off-hand weapon comparisons in `Upgrades.lua`, fixed `HANDS_SUP_AGILITY` (`2613`), modeled `CHEST_MAJOR_MANA` as flat `MANA = 100` instead of `INTELLECT`, fixed Thorium Brotherhood `1H`/`2H` *Mighty Intellect*/*Spirit* `source = "CORE"`, expanded `ALL_RES` properly in `Enchants:ScoreEnchant`, removed `EXPERTISE` from `RANGED` in `PrioGenerator.lua`, added `WEAPON_SKILL`/`MELEE_HIT`/`RANGED_HIT` to `DYNAMIC_TO_PAWN` in `ImportExport.lua`, fixed `Caps.MakeDefaultCaps(role)` argument mismatches, narrowed `IsWrongFactionItem` checks to explicit requirement lines, and switched `delBisBtn` confirmation in `UI.lua` to localized `DELETE_CONFIRM_WORD`.

---

## [1.2.5-beta] - 2026-12-03
### Fixed
* **Stat Priority Generator – No Automatic Primary Attribute Synergies for Unselected Stats (`PrioGenerator.lua`):** Restricted primary attribute synergies (`STRENGTH`, `AGILITY`, `INTELLECT`) in `CalculateWeights` to apply only when the attribute is explicitly included in Column 2 (`prioList`, `direct > 0`). Omitted primary attributes now strictly remain `0`, preventing unselected stats (e.g., `AGILITY` on a Protection Paladin) from outweighing explicitly prioritized stats (e.g., `INTELLECT`). Background synergies for non-selectable weapon stats (`MELEE_HIT`, `RANGED_HIT`, `WEAPON_SKILL`, `OFFHAND_DPS`) and mandatory role baselines remain unchanged.

### Changed
* Updated addon metadata version to `1.2.5-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.2.4-beta] - 2026-12-02
### Changed
* **Stat Priority Generator – Background Weapon Synergies (`PrioGenerator.lua`):** Removed `MELEE_HIT`, `RANGED_HIT`, and `WEAPON_SKILL` from selectable Stat Priority Generator lists (Column 1 including *"Show all class stats"*), default priority lists, and existing-profile derivation (`weights > 0` / saved `prioList`). All three remain active as automatic internal `[Synergy]` calculations (`MELEE_HIT` via `MELEE_DPS`, `RANGED_HIT` via `RANGED_DPS`, and `WEAPON_SKILL` via `0.4 * HIT + 0.2 * EXPERTISE` for non-Druid `TANK`/`MELEE` roles) and stay editable in the *Weights* tab and Pawn v1 import/export.
* **Unambiguous Weapon Hit Damage Labels (all 10 `Locales\*.lua`):** Renamed `MELEE_HIT` and `RANGED_HIT` labels across all 10 client locales to clearly indicate average weapon damage per hit/shot (e.g., `enUS`: `Melee Damage / Hit (Avg)` / `Ranged Damage / Shot (Avg)`, `deDE`: `Nahkampfschaden / Schlag (Ø)` / `Fernkampfschaden / Schuss (Ø)`) to prevent confusion with Hit Chance `%`.
* Updated addon metadata version to `1.2.4-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.2.3-beta] - 2026-12-02
### Changed
* **Version Sync Release (GitHub & CurseForge):** Forward beta release `v1.2.3-beta` aligning GitHub and CurseForge packaging with the WoW: Forever Health-per-Stamina hotfix (`Caps.lua`: `HEALTH_PER_STAMINA = 15`, `ARMOR_TANK_REF_HEALTH = 8250`; tank starter `ARMOR` weights in `Scales.lua` unchanged).
* Unified addon metadata version to `1.2.3-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.2.2-beta] - 2026-12-02
### Added
* **Stat Priority Generator – "Show all class stats" Checkbox (`PrioGenerator.lua`, `UI.lua`, all 10 `Locales\*.lua`):** Added an optional checkbox (disabled by default) directly above Column 1 (*Available stats*) that shows the union of all stats usable by the active class across all roles, while keeping class-foreign stats hidden and preserving already-selected Column 2 entries when unchecked.
* **Optional Spell Damage & Healing Targets (`Caps.lua`, `Scales.lua`, `UI.lua`, all 10 `Locales\*.lua`):** Added optional targets for Spell Damage (`spellDamageTarget`, incl. school damage) and Healing (`healingTarget`) defaulting to `0` (disabled), with class-based visibility in `UI.lua`, scrollable configuration panel (`cfgScroll`), mouseover tooltips, live status bars when `> 0`, and delta soft-cap downvaluation above the target.

### Changed
* **WoW: Forever Health-per-Stamina Hotfix (`Caps.lua`):** Updated `HEALTH_PER_STAMINA` from `10` to `15` and adjusted `ARMOR_TANK_REF_HEALTH` from `6000` to `8250` in `ArmorWorthInStamina` to match the Forever hotfix (15 HP per Stamina above 20, alongside up to +20% enemy damage) without double-penalizing Tank starter armor weights.
* **Reverted Experimental Combat Freeze (`Caps.lua`, `Core.lua`):** Standard live/out-of-combat stat and aura evaluation remains active without combat freeze (known brief timing discrepancy when *Holy Shield* expires in combat, as documented in `Bugfix.md`).
* Synchronized all 10 client locales (`280 / 280` keys aligned) and updated addon version to `1.2.2-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.2.1-beta] - 2026-11-28
### Fixed
* **Mount, Movement, Run & Swim Speed Excluded from `HASTE` (`Parser.lua`, all 10 `Locales\*.lua`):** Explicitly excluded mount, movement, run, and swim speed tooltip lines (e.g., Carrot on a Stick / Karotte am Stiel) across all 10 client locales so non-combat speed effects are never parsed as combat `HASTE`.
* **Combined & Split Spell Damage + Healing Parsing (`Parser.lua`, all 10 `Locales\*.lua`):** Parsed combined (damage and healing done by magical spells and effects by up to X) and split (healing ... by up to X and damage ... by up to Y) formulations accurately across all 10 locales, setting `SPELL_DAMAGE` and `HEALING` directly so `healingToDamageFallback` (`1/3`) only applies to pure healing items with no explicit spell damage.
* **Upgrade Detection Against Equipped `score == 0` Items (`Upgrades.lua`):** Replaced unconditional trinket/relic `blind` suppression with `IsUnscoreableZero` (checking actual `#unread > 0` or `hasProcOrUse`), prioritized evaluable/empty slots in multi-slot comparisons (rings/trinkets), populated `replaceNote` when replacing zero-score items in single-slot and 2H comparisons, and ensured any usable item with `candidateScore > 0.01` replacing a `baselineScore <= 0` item is cleanly flagged as an upgrade (+X points without division by zero, including tooltip note and bag/quest arrows).

### Changed
* Unified addon metadata version to `1.2.1-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.2.0-beta] - 2026-11-24
### Added
* **Drag-and-Drop Priority Reordering (`UI.lua`, all 10 `Locales\*.lua`):** Replaced the `^`/`v` arrow buttons in Column 2 (*Your priority*) of the Stat Priority Generator with native drag-and-drop reordering featuring grip handles, a floating ghost row, an insertion indicator bar, automatic edge-scrolling for long 17+ stat lists, and instant live preview updates in Column 3 (while keeping the `x` remove button).
* **Context-Aware Stat Priority Generator Loading & Persistence (`PrioGenerator.lua`, `Scales.lua`, `UI.lua`):** Opening the Stat Priority Generator now initializes based on the active profile context instead of always resetting to defaults: new empty profiles start empty, generator-created/applied and copied profiles preserve their exact saved `prioList` and `genRole`, and templates or existing/imported profiles without a saved list derive their priority descending from weights `> 0` (budget-normalized). *Load default prio* remains available for manual resets.
* **Expertise Support for `RANGED` / Hunter (`PrioGenerator.lua`):** Unlocked `EXPERTISE` (item-budget factor `11.0`) for the `RANGED` role in the Stat Priority Generator so ranged Hunter profiles (e.g., Beast Mastery) can weight Expertise and track the Expertise cap bar in *Caps & Dynamics*.

### Changed
* **Ranged Hit Mode Auto-Resolution (`PrioGenerator.lua`):** `BuildCapsForRole` now sets `hitMode = "auto"` for `RANGED` profiles so `Caps:ResolveHitKind` resolves `"ranged"` cleanly without triggering the melee Dual-Wield white-hit soft cap on dual stat-sticks.
* Added localized strings `Drag to reorder` and `Click + on the left to add stats.` across all 10 client locales (`275 / 275` keys aligned).
* Unified addon metadata version to `1.2.0-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [1.1.0-beta] - 2026-11-20
### Added
* **Optional Percentage Stat Scaling Below Level 60 (`Caps.lua`, `UI.lua`, all 10 `Locales\*.lua`):** Added the per-profile `Scale % stats below level 60` checkbox (`scalePercentByLevel`) with live scaling factor indicator and tooltip in *Caps & Dynamics*, proportionally scaling multiplicative percentage stats (`Crit`, `Hit`, `Haste`, `Expertise`, `Dodge`, `Parry`, `Block`) by `PlayerLevel / 60` while leveling (`1.00` at level 60).
* **Pairwise Weapon Evaluation & Bag Partner Matching (`Upgrades.lua`, `Scales.lua`, `PrioGenerator.lua`, `Caps.lua`):** Added full pairwise weapon comparisons (`2H` vs `1H + Shield/Off-Hand`, Dual-Wield MH/OH combinations, and best-partner lookup from bags) alongside `MELEE_HIT` / `RANGED_HIT` / `OFFHAND_DPS` synergies.
* **Explicit Multi-Slot Replacement Notes in Tooltips (`Upgrades.lua`, `Tooltip.lua`, all 10 `Locales\*.lua`):** Upgrade tooltip lines now display which slot or equipped item would be replaced (Rings, Trinkets, Main Hand, Off Hand, `MH + OH`), including clear MH-to-OH swap notes (e.g., `(Main hand, Worn Dagger → Off hand)`).
* **Automatic Permanent Class Unusable Filters (`Scales.lua`, `PrioGenerator.lua`, `ImportExport.lua`, `UI.lua`):** Applied `CLASS_UNUSABLE_DEFAULTS` across starter profiles, newly created profiles, Stat Prio Generator outputs, and Pawn-v1 imports for all 9 classes while keeping lower wearable armor classes and Level-40 unlockable armor types unlocked.

### Changed
* **Full 10-Locale `Getting started / About` Localization (`UI.lua`, all 10 `Locales\*.lua`):** Localized the entire *Getting started / About* tab (author/license header, section descriptions, Druid Bear Form notice, and slash-command reference) across all 10 client locales (`273 / 273` keys aligned).
* **Temporary Equip Restrictions Kept Eligible for Upgrades (`Parser.lua`, `Upgrades.lua`):** Separated permanent class usability (`IsUsable`) from temporary equip requirements (`CanEquipNow` such as `minLevel > PlayerLevel()`, untrained weapon skills, or Level-40 mail/plate locks) so future upgrades still show percentage gains in tooltips.
* Unified addon metadata version to `1.1.0-beta` in `PawnDynamic.toc` and `Core.lua`.

### Fixed
* **Cloak Exemption from Cloth Filter (`Parser.lua`, `Scales.lua`, `Upgrades.lua`):** Explicitly exempted `INVTYPE_CLOAK` from the `IsCloth` unusable check (`classID = 4, subclassID = 1`) so cloaks are always evaluated.
* **Real Dual-Wield Availability Check & MH→OH Swap Guard (`Upgrades.lua`):** Replaced the unconditional class check in `CanDualWield` with `IsSpellKnown(674)` / `IsPlayerSpell(674)` / `_G.CanDualWield()` plus Classic level fallbacks (`ROGUE >= 10`, `WARRIOR`/`HUNTER >= 20`), prevented inferior weapons from swapping the current Main Hand into an empty Off Hand (`sMH > mainOnlyScore + 0.01`), and fixed `replacedName` falling back to `main.name` when the Off Hand slot was empty.

---

## [1.0.0-beta] - 2026-11-19
### Added
* **Branding & Addon Icon:** Added high-resolution `PD` CurseForge logo (`512x512`) and native in-game `Media\Icon.tga` (`128x128`, 32-bit uncompressed TGA) wired via `## IconTexture: Interface\AddOns\PawnDynamic\Media\Icon`.
* **WoW-Style Profile Deletion Confirmation:** Deleting a custom profile now requires typing the localized confirmation keyword (`DELETE` in `enUS`, `LÖSCHEN` in `deDE`, and equivalent localized words in all 10 supported locales; case-insensitive) with live validation keeping the confirmation button disabled until the keyword matches.
* **Beta Release Packaging:** Added MIT `LICENSE`, `.gitignore`, `README.md`, `changelog.md`, and clean release packaging (`PawnDynamic_v1.0.0-beta.zip`).

### Changed
* Unified addon metadata version to `1.0.0-beta` in `PawnDynamic.toc` and `Core.lua`.

---

## [0.2.4] - 2026-11-18
### Added
* **Stat Priority Generator (`PrioGenerator.lua`):** Integrated priority-to-weight builder supporting `TANK`, `MELEE`, `RANGED`, `CASTER`, and `HEALER` roles filtered by class. Converts plain priority order into balanced stat weights using WoW Classic item-budget factors, automatic primary-stat synergies (e.g., Armor → Agility, AP → Strength/Agility, Spell Crit → Intellect), class/role baselines, and strict `0`-weighting for irrelevant stats.
* **Two-Column Priority UI & Dynamic Scrollbars (`UI.lua`):** Added the modal Stat Prio Generator dialog (up/down reordering, quick add/remove, live weight preview, create-as-new or apply-to-profile) and vertical scrollbars for long 17+ priority lists.

### Fixed
* **UI Overlap in `Caps & Dynamics` (`UI.lua`):** Wrapped cap bars inside a clipped scroll area (`barsScroll`) so large sets of active caps and resistance bars never overflow into notes or configuration controls.
* **Hybrid Auto Hit-Mode Heuristic (`Caps.lua`):** Refined `ResolveHitKind` for `PALADIN`, `SHAMAN`, and `DRUID` to compare weighted `casterScore` vs. `meleeScore` instead of treating any hybrid spell weight as pure caster.
* **Avoidance Detail Line Readability (`Caps.lua`, `Locales\*.lua`):** Replaced overly terse single-letter tags with clean single-line localized labels separated by middots (`Miss ... · Dodge ... · Parry ... · Block ...`).

---

## [0.2.3] - 2026-11-17
### Added
* **Manual Hit Mode Selector (`Caps.lua`, `UI.lua`, all 10 `Locales\*.lua`):** Added per-profile `hitMode` (`Auto` / `Melee` / `Spell`) toggle for hybrid classes.
* **Pawn v1 Import Hardening (`ImportExport.lua`, `Scales.lua`):** Added quote-aware splitting, `NaN`/`inf` guards, safe ignoring of unknown retail/SimC tags, and guaranteed `caps` table initialization.

### Fixed
* Fixed **Normalize values** checkbox click handler (`and nil or 1` Lua evaluation bug) in `UI.lua` and cache invalidation in `Scales.lua`.
* Enforced single-line formatting (`SetWordWrap(false)`) and uniform row spacing on `Avoidance (Uncrushable)` details in `UI.lua`.

---

## [0.2.2] - 2026-11-16
### Added
* **Magic Resistance Cap Engine (`Caps.lua`, `UI.lua`, all 10 `Locales\*.lua`):** Added level- and target-scaled hard caps (`(PlayerLevel + TargetOffset) * 5`, 75% average DR) for Fire, Frost, Nature, Shadow, and Arcane Resistance (including `AllResist` handling), read via `UnitResistance("player", school)`.
* **Optional `+60` Raid Resistance Buff Offset:** Added per-profile toggle (`Include Raid Resistance Buff (+60)`) with live `UNIT_AURA` double-counting protection; dynamically hidden in `Caps & Dynamics` unless a resistance stat has weight `> 0`.

---

## [0.2.1] - 2026-11-15
### Added
* **Form & Stance Awareness (`Core.lua`):** Registered `UPDATE_SHAPESHIFT_FORM` for instant cache invalidation and UI updates on Druid forms and Warrior stances.
* **Context-Filtered Cap Bars (`UI.lua`):** Dynamically hides irrelevant cap bars without gaps and filters `Avoidance (Uncrushable)` strictly to shield-bearing classes (`WARRIOR`, `PALADIN`, `SHAMAN` without `INVTYPE_HOLDABLE`).
* **Druid Bear Form Notice & Spirit Target UX (`UI.lua`, `Caps.lua`):** Added contextual Bear Form reminder when tanking/weighting armor, plus clear help text and live current value next to the Spirit Target input.

### Changed
* Replaced legacy cap terminology across all 10 locales with player-friendly labels (`Hit cap (%)`, `Spell hit cap (%)`, `Defense (Crit immune)`, `Avoidance (Uncrushable)`, `Haste cap (GCD)`).

---

## [0.2.0] - 2026-11-14
### Added
* **Exact Level- & Target-Dynamic Cap Formulas (`Caps.lua`):** Introduced per-profile `targetMode` (`auto`, `+0`, `+2`, `+3`) with exact physical/spell Hit caps (`5/4%`, `6/6%`, `8/17%`), Defense crit-immunity (`Level * 5 + 125/135/140`), dynamic Dual-Wield off-hand/white-hit de-weighting, Armor 75% DR cap, and Avoidance uncrushable caps (`100% / 101.6% / 102.4%`).
* **Double-Count Prevention (`Talents.lua`, `Core.lua`):** Registered `UNIT_AURA` (`player` filter) and separated passive character-sheet talents, school-specific talents, and active combat buffs (e.g., *Holy Shield*, *Shield Block*).

---

## [0.1.0] - 2026-11-13
### Added
* **Initial Clean-Room Architecture (`PawnDynamic`):** Pure-Lua (zero XML) modular addon for WoW Classic Forever (`16001`) featuring `issecretvalue`-safe `Plain()` wrappers, two-tier generation caching, native `C_TooltipInfo` + multi-locale tooltip stat parser (`10` client locales), `C_Traits` / `C_ClassTalents` scanner, delta-based cap valuation, Pawn v1 import/export, ElvUI-style 6-tab UI, direct item compare, quest/loot arrows, and bag integration (Blizzard Bags, Bagnon, Baganator).