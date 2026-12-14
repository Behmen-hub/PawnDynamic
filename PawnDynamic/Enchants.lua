-- PawnDynamic (MIT License)
-- Central Classic Forever Enchant Database & Cap-Delta Enchant Advisor (Interface 16001).

local _, ns = ...

local Enchants = ns:NewModule("Enchants")
local L = ns.L

------------------------------------------------------------------------
-- Content Unlocking (Internal Only - No UI Filter)
------------------------------------------------------------------------
-- Flip raid/content sources to true as they unlock on WoW Classic Forever.
Enchants.ACTIVE_SOURCES = {
    CORE        = true,  -- Base world, 5-man dungeons, core professions & factions
    ONY         = true,  -- Onyxia's Lair
    FOREVER_NEW = true,  -- WoW Classic Forever custom/new content
    MC          = false, -- Molten Core (not yet unlocked)
    BWL         = false, -- Blackwing Lair (not yet unlocked)
    ZG          = false, -- Zul'Gurub (not yet unlocked)
    AQ          = false, -- Ruins & Temple of Ahn'Qiraj (not yet unlocked)
    NAXX        = false, -- Naxxramas (not yet unlocked)
}

------------------------------------------------------------------------
-- Slot Definitions (reusable for Enchant Advisor & BiS Planner)
------------------------------------------------------------------------

Enchants.SLOTS = {
    { key = "HEAD",      invSlot = 1,  equipLocs = { "INVTYPE_HEAD" },                               labelKey = "Head" },
    { key = "NECK",      invSlot = 2,  equipLocs = { "INVTYPE_NECK" },                               labelKey = "Neck" },
    { key = "SHOULDER",  invSlot = 3,  equipLocs = { "INVTYPE_SHOULDER" },                           labelKey = "Shoulder" },
    { key = "BACK",      invSlot = 15, equipLocs = { "INVTYPE_CLOAK" },                              labelKey = "Back" },
    { key = "CHEST",     invSlot = 5,  equipLocs = { "INVTYPE_CHEST", "INVTYPE_ROBE" },              labelKey = "Chest" },
    { key = "WRIST",     invSlot = 9,  equipLocs = { "INVTYPE_WRIST" },                              labelKey = "Wrist" },
    { key = "HANDS",     invSlot = 10, equipLocs = { "INVTYPE_HAND" },                               labelKey = "Hands" },
    { key = "LEGS",      invSlot = 7,  equipLocs = { "INVTYPE_LEGS" },                               labelKey = "Legs" },
    { key = "FEET",      invSlot = 8,  equipLocs = { "INVTYPE_FEET" },                               labelKey = "Feet" },
    { key = "WEAPON_1H", invSlot = 16, equipLocs = { "INVTYPE_WEAPON", "INVTYPE_WEAPONMAINHAND", "INVTYPE_WEAPONOFFHAND" }, labelKey = "Weapon (1H)" },
    { key = "WEAPON_2H", invSlot = 16, equipLocs = { "INVTYPE_2HWEAPON" },                           labelKey = "Weapon (2H)" },
    { key = "SHIELD",    invSlot = 17, equipLocs = { "INVTYPE_SHIELD" },                             labelKey = "Shield" },
    { key = "OFFHAND",   invSlot = 17, equipLocs = { "INVTYPE_HOLDABLE" },                           labelKey = "Off-hand frill" },
    { key = "RANGED",    invSlot = 18, equipLocs = { "INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT" },      labelKey = "Ranged" },
}

local SLOT_BY_EQUIPLOC = {}
for _, slotDef in ipairs(Enchants.SLOTS) do
    for _, loc in ipairs(slotDef.equipLocs) do
        SLOT_BY_EQUIPLOC[loc] = slotDef.key
    end
end

------------------------------------------------------------------------
-- Classic / Forever Enchant Catalog
------------------------------------------------------------------------

Enchants.CATALOG = {
    -- HEAD (Librams & ZG Arcanums)
    { id = "HEAD_LIBRAM_VORACITY_AGI",  slot = "HEAD", enchantID = 1508, spellID = 15401, nameKey = "Lesser Arcanum of Voracity",     fallbackName = "Arcanum of Voracity (+8 Agility)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { AGILITY = 8 } },
    { id = "HEAD_LIBRAM_VORACITY_STR",  slot = "HEAD", enchantID = 1506, spellID = 15400, nameKey = "Lesser Arcanum of Voracity",     fallbackName = "Arcanum of Voracity (+8 Strength)",              source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STRENGTH = 8 } },
    { id = "HEAD_LIBRAM_VORACITY_STA",  slot = "HEAD", enchantID = 1507, spellID = 15402, nameKey = "Lesser Arcanum of Voracity",     fallbackName = "Arcanum of Voracity (+8 Stamina)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STAMINA = 8 } },
    { id = "HEAD_LIBRAM_VORACITY_INT",  slot = "HEAD", enchantID = 1509, spellID = 15403, nameKey = "Lesser Arcanum of Voracity",     fallbackName = "Arcanum of Voracity (+8 Intellect)",             source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { INTELLECT = 8 } },
    { id = "HEAD_LIBRAM_PROTECTION",    slot = "HEAD", enchantID = 1505, spellID = 15397, nameKey = "Lesser Arcanum of Protection",   fallbackName = "Lesser Arcanum of Protection (+1% Dodge)",       source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { DODGE = 1 } },
    { id = "HEAD_LIBRAM_RAPIDITY",      slot = "HEAD", enchantID = 2543, spellID = 22840, nameKey = "Arcanum of Rapidity",            fallbackName = "Arcanum of Rapidity (+1% Haste)",                source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { HASTE = 1 } },
    { id = "HEAD_LIBRAM_FOCUS",         slot = "HEAD", enchantID = 2544, spellID = 22844, nameKey = "Arcanum of Focus",               fallbackName = "Arcanum of Focus (+8 Spell Damage & Healing)",   source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { SPELL_DAMAGE = 8, HEALING = 8 } },
    { id = "HEAD_LIBRAM_PROTECTION_DM", slot = "HEAD", enchantID = 2545, spellID = 22846, nameKey = "Arcanum of Protection",          fallbackName = "Arcanum of Protection (+1% Dodge)",              source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { DODGE = 1 } },
    { id = "HEAD_LIBRAM_CONSTITUTION",  slot = "HEAD", enchantID = 1503, spellID = 15389, nameKey = "Lesser Arcanum of Constitution", fallbackName = "Arcanum of Constitution (+100 Health)",          source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STAMINA = 6.67 } },
    { id = "HEAD_LIBRAM_TENACITY",      slot = "HEAD", enchantID = 1504, spellID = 15394, nameKey = "Lesser Arcanum of Tenacity",     fallbackName = "Arcanum of Tenacity (+125 Armor)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { ARMOR = 125 } },
    { id = "HEAD_ZG_WARRIOR",           slot = "HEAD", enchantID = 2583, spellID = 24149, class = "WARRIOR", fallbackName = "Presence of Might (+10 Sta, +7 Def, +15 BV)",      source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, DEFENSE = 7, BLOCK_VALUE = 15 } },
    { id = "HEAD_ZG_PALADIN",           slot = "HEAD", enchantID = 2584, spellID = 24150, class = "PALADIN", fallbackName = "Syncretist's Sigil (+10 Sta, +7 Def, +24 Heal)",   source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, DEFENSE = 7, HEALING = 24 } },
    { id = "HEAD_ZG_ROGUE",             slot = "HEAD", enchantID = 2585, spellID = 24151, class = "ROGUE",   fallbackName = "Death's Embrace (+28 AP, +1% Dodge)",              source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { ATTACK_POWER = 28, DODGE = 1 } },
    { id = "HEAD_ZG_HUNTER",            slot = "HEAD", enchantID = 2586, spellID = 24152, class = "HUNTER",  fallbackName = "Falcon's Call (+24 RAP, +10 Sta, +1% Hit)",        source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { RANGED_AP = 24, STAMINA = 10, HIT = 1 } },
    { id = "HEAD_ZG_SHAMAN",            slot = "HEAD", enchantID = 2587, spellID = 24153, class = "SHAMAN",  fallbackName = "Vodouisant's Vigilant Embrace (+15 Int, +13 SP/Heal)", source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { INTELLECT = 15, SPELL_DAMAGE = 13, HEALING = 13 } },
    { id = "HEAD_ZG_MAGE",              slot = "HEAD", enchantID = 2588, spellID = 24154, class = "MAGE",    fallbackName = "Presence of Sight (+18 Spell Damage, +1% Spell Hit)", source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { SPELL_DAMAGE = 18, HIT = 1 } },
    { id = "HEAD_ZG_WARLOCK",           slot = "HEAD", enchantID = 2589, spellID = 24155, class = "WARLOCK", fallbackName = "Hoodoo Hex (+10 Sta, +18 Spell Damage)",         source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, SPELL_DAMAGE = 18 } },
    { id = "HEAD_ZG_PRIEST",            slot = "HEAD", enchantID = 2590, spellID = 24156, class = "PRIEST",  fallbackName = "Prophetic Aura (+10 Sta, +4 MP5, +24 Heal)",       source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, MP5 = 4, HEALING = 24 } },
    { id = "HEAD_ZG_DRUID",             slot = "HEAD", enchantID = 2591, spellID = 24157, class = "DRUID",   fallbackName = "Animist's Caress (+10 Sta, +10 Int, +24 Heal)",    source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, INTELLECT = 10, HEALING = 24 } },

    -- LEGS (mirror Librams & ZG Arcanums; usable on Leg slot)
    { id = "LEGS_LIBRAM_VORACITY_AGI",  slot = "LEGS", enchantID = 1508, spellID = 15401, nameKey = "Lesser Arcanum of Voracity",   fallbackName = "Arcanum of Voracity (+8 Agility)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { AGILITY = 8 } },
    { id = "LEGS_LIBRAM_VORACITY_STR",  slot = "LEGS", enchantID = 1506, spellID = 15400, nameKey = "Lesser Arcanum of Voracity",   fallbackName = "Arcanum of Voracity (+8 Strength)",              source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STRENGTH = 8 } },
    { id = "LEGS_LIBRAM_VORACITY_STA",  slot = "LEGS", enchantID = 1507, spellID = 15402, nameKey = "Lesser Arcanum of Voracity",   fallbackName = "Arcanum of Voracity (+8 Stamina)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STAMINA = 8 } },
    { id = "LEGS_LIBRAM_VORACITY_INT",  slot = "LEGS", enchantID = 1509, spellID = 15403, nameKey = "Lesser Arcanum of Voracity",   fallbackName = "Arcanum of Voracity (+8 Intellect)",             source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { INTELLECT = 8 } },
    { id = "LEGS_LIBRAM_PROTECTION",    slot = "LEGS", enchantID = 1505, spellID = 15397, nameKey = "Lesser Arcanum of Protection", fallbackName = "Lesser Arcanum of Protection (+1% Dodge)",       source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { DODGE = 1 } },
    { id = "LEGS_LIBRAM_RAPIDITY",      slot = "LEGS", enchantID = 2543, spellID = 22840, nameKey = "Arcanum of Rapidity",          fallbackName = "Arcanum of Rapidity (+1% Haste)",                source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { HASTE = 1 } },
    { id = "LEGS_LIBRAM_FOCUS",         slot = "LEGS", enchantID = 2544, spellID = 22844, nameKey = "Arcanum of Focus",             fallbackName = "Arcanum of Focus (+8 Spell Damage & Healing)",   source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { SPELL_DAMAGE = 8, HEALING = 8 } },
    { id = "LEGS_LIBRAM_PROTECTION_DM", slot = "LEGS", enchantID = 2545, spellID = 22846, nameKey = "Arcanum of Protection",        fallbackName = "Arcanum of Protection (+1% Dodge)",              source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_DM", stats = { DODGE = 1 } },
    { id = "LEGS_LIBRAM_CONSTITUTION",  slot = "LEGS", enchantID = 1503, spellID = 15389, nameKey = "Lesser Arcanum of Constitution", fallbackName = "Arcanum of Constitution (+100 Health)",        source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { STAMINA = 6.67 } },
    { id = "LEGS_LIBRAM_TENACITY",      slot = "LEGS", enchantID = 1504, spellID = 15394, nameKey = "Lesser Arcanum of Tenacity",   fallbackName = "Arcanum of Tenacity (+125 Armor)",               source = "CORE", originKey = "ENCHANT_ORIGIN_LIBRAM_BS", stats = { ARMOR = 125 } },
    { id = "LEGS_ZG_WARRIOR",           slot = "LEGS", enchantID = 2583, spellID = 24149, class = "WARRIOR", fallbackName = "Presence of Might (+10 Sta, +7 Def, +15 BV)",      source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, DEFENSE = 7, BLOCK_VALUE = 15 } },
    { id = "LEGS_ZG_PALADIN",           slot = "LEGS", enchantID = 2584, spellID = 24150, class = "PALADIN", fallbackName = "Syncretist's Sigil (+10 Sta, +7 Def, +24 Heal)",   source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, DEFENSE = 7, HEALING = 24 } },
    { id = "LEGS_ZG_ROGUE",             slot = "LEGS", enchantID = 2585, spellID = 24151, class = "ROGUE",   fallbackName = "Death's Embrace (+28 AP, +1% Dodge)",              source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { ATTACK_POWER = 28, DODGE = 1 } },
    { id = "LEGS_ZG_HUNTER",            slot = "LEGS", enchantID = 2586, spellID = 24152, class = "HUNTER",  fallbackName = "Falcon's Call (+24 RAP, +10 Sta, +1% Hit)",        source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { RANGED_AP = 24, STAMINA = 10, HIT = 1 } },
    { id = "LEGS_ZG_SHAMAN",            slot = "LEGS", enchantID = 2587, spellID = 24153, class = "SHAMAN",  fallbackName = "Vodouisant's Vigilant Embrace (+15 Int, +13 SP/Heal)", source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { INTELLECT = 15, SPELL_DAMAGE = 13, HEALING = 13 } },
    { id = "LEGS_ZG_MAGE",              slot = "LEGS", enchantID = 2588, spellID = 24154, class = "MAGE",    fallbackName = "Presence of Sight (+18 Spell Damage, +1% Spell Hit)", source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { SPELL_DAMAGE = 18, HIT = 1 } },
    { id = "LEGS_ZG_WARLOCK",           slot = "LEGS", enchantID = 2589, spellID = 24155, class = "WARLOCK", fallbackName = "Hoodoo Hex (+10 Sta, +18 Spell Damage)",         source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, SPELL_DAMAGE = 18 } },
    { id = "LEGS_ZG_PRIEST",            slot = "LEGS", enchantID = 2590, spellID = 24156, class = "PRIEST",  fallbackName = "Prophetic Aura (+10 Sta, +4 MP5, +24 Heal)",       source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, MP5 = 4, HEALING = 24 } },
    { id = "LEGS_ZG_DRUID",             slot = "LEGS", enchantID = 2591, spellID = 24157, class = "DRUID",   fallbackName = "Animist's Caress (+10 Sta, +10 Int, +24 Heal)",    source = "ZG", originKey = "ENCHANT_ORIGIN_ZG", stats = { STAMINA = 10, INTELLECT = 10, HEALING = 24 } },

    -- SHOULDER (Zul'Gurub & Naxxramas & Argent Dawn)
    { id = "SHDR_NAXX_MIGHT",           slot = "SHOULDER", enchantID = 2717, spellID = 29483, fallbackName = "Might of the Scourge (+26 AP, +1% Crit)",          source = "NAXX", originKey = "ENCHANT_ORIGIN_NAXX",        stats = { ATTACK_POWER = 26, RANGED_AP = 26, CRIT = 1 } },
    { id = "SHDR_NAXX_POWER",           slot = "SHOULDER", enchantID = 2721, spellID = 29467, fallbackName = "Power of the Scourge (+15 Spell Dmg, +1% Crit)",   source = "NAXX", originKey = "ENCHANT_ORIGIN_NAXX",        stats = { SPELL_DAMAGE = 15, CRIT = 1 } },
    { id = "SHDR_NAXX_RESIL",           slot = "SHOULDER", enchantID = 2715, spellID = 29475, fallbackName = "Resilience of the Scourge (+31 Heal, +5 MP5)",     source = "NAXX", originKey = "ENCHANT_ORIGIN_NAXX",        stats = { HEALING = 31, MP5 = 5 } },
    { id = "SHDR_NAXX_FORT",            slot = "SHOULDER", enchantID = 2716, spellID = 29480, fallbackName = "Fortitude of the Scourge (+16 Sta, +100 Armor)",   source = "NAXX", originKey = "ENCHANT_ORIGIN_NAXX",        stats = { STAMINA = 16, ARMOR = 100 } },
    { id = "SHDR_ZG_MIGHT",             slot = "SHOULDER", enchantID = 2606, spellID = 24422, fallbackName = "Zandalar Signet of Might (+30 AP)",                source = "ZG",   originKey = "ENCHANT_ORIGIN_ZG",          stats = { ATTACK_POWER = 30, RANGED_AP = 30 } },
    { id = "SHDR_ZG_MOJO",              slot = "SHOULDER", enchantID = 2605, spellID = 24421, fallbackName = "Zandalar Signet of Mojo (+18 Spell Damage/Heal)",  source = "ZG",   originKey = "ENCHANT_ORIGIN_ZG",          stats = { SPELL_DAMAGE = 18, HEALING = 18 } },
    { id = "SHDR_ZG_SERENITY",          slot = "SHOULDER", enchantID = 2604, spellID = 24420, fallbackName = "Zandalar Signet of Serenity (+33 Healing)",        source = "ZG",   originKey = "ENCHANT_ORIGIN_ZG",          stats = { HEALING = 33 } },
    { id = "SHDR_AD_CHROMATIC",         slot = "SHOULDER", enchantID = 2488, spellID = 22599, nameKey = "Chromatic Mantle of the Dawn", fallbackName = "Chromatic Mantle of the Dawn (+5 All Res)",        source = "CORE", originKey = "ENCHANT_ORIGIN_ARGENT_DAWN", stats = { ALL_RES = 5 } },

    -- NECK (Forever: Commerce Authority / Supply Logistics)
    { id = "NECK_STRENGTH",             slot = "NECK", enchantID = 856,  spellID = 1249019, fallbackName = "Enchant Necklace - Strength (+5 Strength)",                          source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { STRENGTH = 5 } },
    { id = "NECK_AGILITY",              slot = "NECK", enchantID = 904,  spellID = 1249059, fallbackName = "Enchant Necklace - Agility (+5 Agility)",                            source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { AGILITY = 5 } },
    { id = "NECK_SPELL_POWER",          slot = "NECK", enchantID = 8218, spellID = 1249057, fallbackName = "Enchant Necklace - Spell Power (+6 Spell Power)",                    source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { SPELL_DAMAGE = 6, HEALING = 6 } },
    { id = "NECK_HEALING_POWER",        slot = "NECK", enchantID = 8219, spellID = 1249058, fallbackName = "Enchant Necklace - Healing Power (+11 Healing, +4 Spell Dmg)",       source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { HEALING = 11, SPELL_DAMAGE = 4 } },
    { id = "NECK_DEFLECTION",           slot = "NECK", enchantID = 925,  spellID = 1249060, fallbackName = "Enchant Necklace - Deflection (+5 Defense)",                         source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { DEFENSE = 5 } },

    -- BACK (Cloak)
    { id = "BACK_LESSER_AGI",           slot = "BACK", enchantID = 849,  spellID = 13882,   fallbackName = "Enchant Cloak - Lesser Agility (+3 Agility)",      source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { AGILITY = 3 } },
    { id = "BACK_AGILITY_5",            slot = "BACK", enchantID = 7667, spellID = 1219587, fallbackName = "Enchant Cloak - Agility (+5 Agility)",             source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = { AGILITY = 5 } },
    { id = "BACK_SUBTLETY",             slot = "BACK", enchantID = 2621, spellID = 25084, isUtility = true, fallbackName = "Enchant Cloak - Subtlety (-2% Threat)",            source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = {} },
    { id = "BACK_DODGE",                slot = "BACK", enchantID = 2622, spellID = 25086, fallbackName = "Enchant Cloak - Dodge (+1% Dodge)",                source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { DODGE = 1 } },
    { id = "BACK_SUP_DEFENSE",          slot = "BACK", enchantID = 1889, spellID = 20015, fallbackName = "Enchant Cloak - Superior Defense (+70 Armor)",     source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { ARMOR = 70 } },
    { id = "BACK_GREATER_RES",          slot = "BACK", enchantID = 1888, spellID = 20014, fallbackName = "Enchant Cloak - Greater Resistance (+5 All Res)",  source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { ALL_RES = 5 } },
    { id = "BACK_GREATER_FIRE",         slot = "BACK", enchantID = 2619, spellID = 25081, fallbackName = "Enchant Cloak - Greater Fire Res (+15 Fire Res)",  source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { FIRE_RES = 15 } },
    { id = "BACK_GREATER_NATURE",       slot = "BACK", enchantID = 2620, spellID = 25082, fallbackName = "Enchant Cloak - Greater Nature Res (+15 Nature Res)", source = "AQ", originKey = "ENCHANT_ORIGIN_AQ",         stats = { NATURE_RES = 15 } },

    -- CHEST
    { id = "CHEST_GREATER_STATS",       slot = "CHEST", enchantID = 1891, spellID = 20025, fallbackName = "Enchant Chest - Greater Stats (+4 All Stats)",     source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STRENGTH = 4, AGILITY = 4, STAMINA = 4, INTELLECT = 4, SPIRIT = 4 } },
    { id = "CHEST_STATS",               slot = "CHEST", enchantID = 928,  spellID = 13941, fallbackName = "Enchant Chest - Stats (+3 All Stats)",             source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STRENGTH = 3, AGILITY = 3, STAMINA = 3, INTELLECT = 3, SPIRIT = 3 } },
    { id = "CHEST_MAJOR_MANA",          slot = "CHEST", enchantID = 1893, spellID = 20028, fallbackName = "Enchant Chest - Major Mana (+100 Mana)",           source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { MANA = 100 } },
    { id = "CHEST_MAJOR_HEALTH",        slot = "CHEST", enchantID = 1892, spellID = 20026,   fallbackName = "Enchant Chest - Major Health (+100 Health)",       source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STAMINA = 6.67 } },
    { id = "CHEST_ABSORPTION",          slot = "CHEST", enchantID = 8220, spellID = 1249071, isUtility = true, fallbackName = "Enchant Chest - Absorption (50 Absorb Proc)", source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = {} },

    -- WRIST
    { id = "WRIST_SUP_STRENGTH",        slot = "WRIST", enchantID = 1885, spellID = 20010,   fallbackName = "Enchant Bracer - Superior Strength (+9 Strength)", source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",  stats = { STRENGTH = 9 } },
    { id = "WRIST_SUP_STAMINA",         slot = "WRIST", enchantID = 1886, spellID = 20011,   fallbackName = "Enchant Bracer - Superior Stamina (+9 Stamina)",   source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",  stats = { STAMINA = 9 } },
    { id = "WRIST_HEALING",             slot = "WRIST", enchantID = 2566, spellID = 23802,   fallbackName = "Enchant Bracer - Healing Power (+24 Healing)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_ARGENT_DAWN", stats = { HEALING = 24 } },
    { id = "WRIST_MANA_REGEN",          slot = "WRIST", enchantID = 2565, spellID = 23801,   fallbackName = "Enchant Bracer - Mana Regeneration (+4 MP5)",      source = "CORE",        originKey = "ENCHANT_ORIGIN_ARGENT_DAWN", stats = { MP5 = 4 } },
    { id = "WRIST_GREATER_INT",         slot = "WRIST", enchantID = 1883, spellID = 20008,   fallbackName = "Enchant Bracer - Greater Intellect (+7 Intellect)",source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",  stats = { INTELLECT = 7 } },
    { id = "WRIST_SUP_SPIRIT",          slot = "WRIST", enchantID = 1884, spellID = 20009,   fallbackName = "Enchant Bracer - Superior Spirit (+9 Spirit)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",  stats = { SPIRIT = 9 } },
    { id = "WRIST_MINOR_INT",           slot = "WRIST", enchantID = 246,  spellID = 1248458, fallbackName = "Enchant Bracer - Minor Intellect (+3 Intellect)",              source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { INTELLECT = 3 } },
    { id = "WRIST_MINOR_HEALING",       slot = "WRIST", enchantID = 8208, spellID = 1248459, fallbackName = "Enchant Bracer - Minor Healing Power (+8 Heal, +3 Spell Dmg)", source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { HEALING = 8, SPELL_DAMAGE = 3 } },
    { id = "WRIST_LESSER_AGI",          slot = "WRIST", enchantID = 8204, spellID = 1248460, fallbackName = "Enchant Bracer - Lesser Agility (+4 Agility)",                 source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { AGILITY = 4 } },
    { id = "WRIST_AGILITY_5",           slot = "WRIST", enchantID = 904,  spellID = 1248497, fallbackName = "Enchant Bracer - Agility (+5 Agility)",                        source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { AGILITY = 5 } },
    { id = "WRIST_LESSER_HEALING",      slot = "WRIST", enchantID = 8209, spellID = 1248498, fallbackName = "Enchant Bracer - Lesser Healing Power (+16 Heal, +6 Spell Dmg)",source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",  stats = { HEALING = 16, SPELL_DAMAGE = 6 } },
    { id = "WRIST_GREATER_AGI",         slot = "WRIST", enchantID = 1887, spellID = 1248500, fallbackName = "Enchant Bracer - Greater Agility (+7 Agility)",                source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { AGILITY = 7 } },
    { id = "WRIST_SUP_AGILITY",         slot = "WRIST", enchantID = 7656, spellID = 1248599, fallbackName = "Enchant Bracer - Superior Agility (+9 Agility)",               source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_DUNGEON_DROP", stats = { AGILITY = 9 } },
    { id = "WRIST_SUP_INTELLECT",       slot = "WRIST", enchantID = 1901, spellID = 1248661, fallbackName = "Enchant Bracer - Superior Intellect (+9 Intellect)",           source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = { INTELLECT = 9 } },
    { id = "WRIST_SUP_DEFLECTION",      slot = "WRIST", enchantID = 8214, spellID = 1248665, fallbackName = "Enchant Bracer - Superior Deflection (+9 Defense)",            source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = { DEFENSE = 9 } },
    { id = "WRIST_GREATER_SPELLPOWER",  slot = "WRIST", enchantID = 7665, spellID = 1220624, fallbackName = "Enchant Bracer - Greater Spellpower (+16 Spell Power)",        source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = { SPELL_DAMAGE = 16, HEALING = 16 } },

    -- HANDS
    { id = "HANDS_GREATER_AGI",         slot = "HANDS", enchantID = 931,  spellID = 20012,   fallbackName = "Enchant Gloves - Greater Agility (+7 Agility)",    source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { AGILITY = 7 } },
    { id = "HANDS_SUP_AGILITY",         slot = "HANDS", enchantID = 2613, spellID = 25080,   fallbackName = "Enchant Gloves - Superior Agility (+15 Agility)",  source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { AGILITY = 15 } },
    { id = "HANDS_GREATER_STR",         slot = "HANDS", enchantID = 927,  spellID = 20013,   fallbackName = "Enchant Gloves - Greater Strength (+7 Strength)",  source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STRENGTH = 7 } },
    { id = "HANDS_SUP_STRENGTH",        slot = "HANDS", enchantID = 2563, spellID = 1248640, fallbackName = "Enchant Gloves - Superior Strength (+15 Strength)",source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { STRENGTH = 15 } },
    { id = "HANDS_HEALING",             slot = "HANDS", enchantID = 2617, spellID = 25079,   fallbackName = "Enchant Gloves - Healing Power (+30 Healing)",     source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { HEALING = 30 } },
    { id = "HANDS_FIRE_POWER",          slot = "HANDS", enchantID = 2616, spellID = 25078,   fallbackName = "Enchant Gloves - Fire Power (+20 Fire Dmg)",       source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { FIRE_DAMAGE = 20 } },
    { id = "HANDS_FROST_POWER",         slot = "HANDS", enchantID = 2615, spellID = 25074,   fallbackName = "Enchant Gloves - Frost Power (+20 Frost Dmg)",     source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { FROST_DAMAGE = 20 } },
    { id = "HANDS_SHADOW_POWER",        slot = "HANDS", enchantID = 2614, spellID = 25073,   fallbackName = "Enchant Gloves - Shadow Power (+20 Shadow Dmg)",   source = "AQ",   originKey = "ENCHANT_ORIGIN_AQ",         stats = { SHADOW_DAMAGE = 20 } },
    { id = "HANDS_HOLY_POWER",          slot = "HANDS", enchantID = 7646, spellID = 1213622, fallbackName = "Enchant Gloves - Holy Power (+20 Holy Dmg)",       source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { HOLY_DAMAGE = 20 } },
    { id = "HANDS_ARCANE_POWER",        slot = "HANDS", enchantID = 7647, spellID = 1213626, fallbackName = "Enchant Gloves - Arcane Power (+20 Arcane Dmg)",   source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { ARCANE_DAMAGE = 20 } },
    { id = "HANDS_NATURE_POWER",        slot = "HANDS", enchantID = 8213, spellID = 1248645, fallbackName = "Enchant Gloves - Natural Power (+20 Nature Dmg)",  source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { NATURE_DAMAGE = 20 } },
    { id = "HANDS_MINOR_HASTE",         slot = "HANDS", enchantID = 930,  spellID = 13948,   fallbackName = "Enchant Gloves - Minor Haste (+1% Haste)",         source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { HASTE = 1 } },
    { id = "HANDS_RIDING",              slot = "HANDS", enchantID = 932,  spellID = 13947,   fallbackName = "Enchant Gloves - Riding Skill (+2% Mount Speed)",  source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = {} },
    { id = "HANDS_LOTUS_CLAW",          slot = "HANDS", enchantID = 8695, spellID = 1294054, fallbackName = "Enchant Gloves - Lotus Claw (Herbalism Proc)",     source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_BARKSKIN", stats = {} },

    -- FEET
    { id = "FEET_GREATER_AGI",          slot = "FEET", enchantID = 1887, spellID = 20023,   fallbackName = "Enchant Boots - Greater Agility (+7 Agility)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { AGILITY = 7 } },
    { id = "FEET_GREATER_STA",          slot = "FEET", enchantID = 929,  spellID = 20020,   fallbackName = "Enchant Boots - Greater Stamina (+7 Stamina)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STAMINA = 7 } },
    { id = "FEET_MINOR_SPEED",          slot = "FEET", enchantID = 911,  spellID = 13890,   isUtility = true, fallbackName = "Enchant Boots - Minor Speed (+8% Run Speed)",      source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = {} },
    { id = "FEET_SPEED_FOREVER",        slot = "FEET", enchantID = 8737, spellID = 1328948, isUtility = true, fallbackName = "Enchant Boots - Speed (+8% Run Speed)",            source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = {} },
    { id = "FEET_SPIRIT",               slot = "FEET", enchantID = 851,  spellID = 20024,   fallbackName = "Enchant Boots - Spirit (+5 Spirit)",               source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { SPIRIT = 5 } },

    -- WEAPON 1H
    { id = "W1H_CRUSADER",              slot = "WEAPON_1H", enchantID = 1900, spellID = 20034,   fallbackName = "Enchant Weapon - Crusader (+100 Str Proc)",       source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { ATTACK_POWER = 45 } },
    { id = "W1H_AGILITY_15",            slot = "WEAPON_1H", enchantID = 2564, spellID = 23800,   fallbackName = "Enchant Weapon - Agility (+15 Agility)",          source = "CORE",        originKey = "ENCHANT_ORIGIN_TIMBERMAW",  stats = { AGILITY = 15 } },
    { id = "W1H_STRENGTH_15",           slot = "WEAPON_1H", enchantID = 2563, spellID = 23799,   fallbackName = "Enchant Weapon - Strength (+15 Strength)",        source = "CORE",        originKey = "ENCHANT_ORIGIN_THORIUM",    stats = { STRENGTH = 15 } },
    { id = "W1H_SPELL_POWER",           slot = "WEAPON_1H", enchantID = 2504, spellID = 22749,   fallbackName = "Enchant Weapon - Spell Power (+30 Spell Dmg)",    source = "MC",          originKey = "ENCHANT_ORIGIN_MC",         stats = { SPELL_DAMAGE = 30 } },
    { id = "W1H_HEALING_POWER",         slot = "WEAPON_1H", enchantID = 2505, spellID = 22750,   fallbackName = "Enchant Weapon - Healing Power (+55 Healing)",    source = "MC",          originKey = "ENCHANT_ORIGIN_MC",         stats = { HEALING = 55 } },
    { id = "W1H_MIGHTY_INT",            slot = "WEAPON_1H", enchantID = 2568, spellID = 23804,   fallbackName = "Enchant Weapon - Mighty Intellect (+22 Int)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_THORIUM",    stats = { INTELLECT = 22 } },
    { id = "W1H_MIGHTY_SPIRIT",         slot = "WEAPON_1H", enchantID = 2567, spellID = 23803,   fallbackName = "Enchant Weapon - Mighty Spirit (+20 Spirit)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_THORIUM",    stats = { SPIRIT = 20 } },
    { id = "W1H_SUPERIOR_STRIKING",     slot = "WEAPON_1H", enchantID = 1897, spellID = 20031,   fallbackName = "Enchant Weapon - Superior Striking (+5 Dmg)",     source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { MELEE_HIT = 5 } },
    { id = "W1H_INSIGHT",               slot = "WEAPON_1H", enchantID = 8216, spellID = 1248757, isUtility = true, fallbackName = "Enchant Weapon - Insight (Spirit Proc)",          source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = {} },
    { id = "W1H_RECOVERY",              slot = "WEAPON_1H", enchantID = 8721, spellID = 1248760, isUtility = true, fallbackName = "Enchant Weapon - Recovery (Heal on Parry/Dodge)", source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = {} },
    { id = "W1H_REVELATION",            slot = "WEAPON_1H", enchantID = 8217, spellID = 1248805, isUtility = true, fallbackName = "Enchant Weapon - Revelation (Spell Crit Proc)",   source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",   stats = {} },

    -- WEAPON 2H
    { id = "W2H_AGILITY_25",            slot = "WEAPON_2H", enchantID = 2646, spellID = 27837,   fallbackName = "Enchant 2H Weapon - Agility (+25 Agility)",                     source = "CORE",        originKey = "ENCHANT_ORIGIN_TIMBERMAW",    stats = { AGILITY = 25 } },
    { id = "W2H_CRUSADER",              slot = "WEAPON_2H", enchantID = 1900, spellID = 20034,   fallbackName = "Enchant Weapon - Crusader (+100 Str Proc)",                     source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { ATTACK_POWER = 55 } },
    { id = "W2H_SPELL_POWER",           slot = "WEAPON_2H", enchantID = 2504, spellID = 22749,   fallbackName = "Enchant Weapon - Spell Power (+30 Spell Dmg)",                  source = "MC",          originKey = "ENCHANT_ORIGIN_MC",           stats = { SPELL_DAMAGE = 30 } },
    { id = "W2H_HEALING_POWER",         slot = "WEAPON_2H", enchantID = 2505, spellID = 22750,   fallbackName = "Enchant Weapon - Healing Power (+55 Healing)",                  source = "MC",          originKey = "ENCHANT_ORIGIN_MC",           stats = { HEALING = 55 } },
    { id = "W2H_MIGHTY_INT",            slot = "WEAPON_2H", enchantID = 2568, spellID = 23804,   fallbackName = "Enchant Weapon - Mighty Intellect (+22 Int)",                   source = "CORE",        originKey = "ENCHANT_ORIGIN_THORIUM",      stats = { INTELLECT = 22 } },
    { id = "W2H_MIGHTY_SPIRIT",         slot = "WEAPON_2H", enchantID = 2567, spellID = 23803,   fallbackName = "Enchant Weapon - Mighty Spirit (+20 Spirit)",                   source = "CORE",        originKey = "ENCHANT_ORIGIN_THORIUM",      stats = { SPIRIT = 20 } },
    { id = "W2H_SUPERIOR_IMPACT",       slot = "WEAPON_2H", enchantID = 1896, spellID = 20030,   fallbackName = "Enchant 2H Weapon - Superior Impact (+9 Dmg)",                  source = "CORE",        originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { MELEE_HIT = 9 } },
    { id = "W2H_LESSER_AGILITY",        slot = "WEAPON_2H", enchantID = 2618, spellID = 1248510, fallbackName = "Enchant 2H Weapon - Lesser Agility (+15 Agility)",              source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { AGILITY = 15 } },
    { id = "W2H_LESSER_STRENGTH",       slot = "WEAPON_2H", enchantID = 2563, spellID = 1248511, fallbackName = "Enchant 2H Weapon - Lesser Strength (+15 Strength)",            source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENCHANTING",   stats = { STRENGTH = 15 } },
    { id = "W2H_STRENGTH_25",           slot = "WEAPON_2H", enchantID = 8215, spellID = 1248668, fallbackName = "Enchant 2H Weapon - Strength (+25 Strength)",                   source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_DUNGEON_DROP", stats = { STRENGTH = 25 } },
    { id = "W2H_MIGHTY_SPELL_POWER",    slot = "WEAPON_2H", enchantID = 8211, spellID = 1248607, fallbackName = "Enchant 2H Weapon - Mighty Spell Power (+55 Spell Power)",      source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = { SPELL_DAMAGE = 55, HEALING = 55 } },
    { id = "W2H_MIGHTY_HEALING_POWER",  slot = "WEAPON_2H", enchantID = 8212, spellID = 1248636, fallbackName = "Enchant 2H Weapon - Mighty Healing Power (+100 Heal, +34 Spell Dmg)", source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { HEALING = 100, SPELL_DAMAGE = 34 } },
    { id = "W2H_SPELLBLASTING",         slot = "WEAPON_2H", enchantID = 7662, spellID = 1219580, fallbackName = "Enchant 2H Weapon - Spellblasting (+65 Spell Power)",           source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = { SPELL_DAMAGE = 65, HEALING = 65 } },
    { id = "W2H_INSIGHT",               slot = "WEAPON_2H", enchantID = 8216, spellID = 1248757, isUtility = true, fallbackName = "Enchant Weapon - Insight (Spirit Proc)",                        source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = {} },
    { id = "W2H_RECOVERY",              slot = "WEAPON_2H", enchantID = 8721, spellID = 1248760, isUtility = true, fallbackName = "Enchant Weapon - Recovery (Heal on Parry/Dodge)",               source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = {} },
    { id = "W2H_REVELATION",            slot = "WEAPON_2H", enchantID = 8217, spellID = 1248805, isUtility = true, fallbackName = "Enchant Weapon - Revelation (Spell Crit Proc)",                 source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE",     stats = {} },

    -- OFFHAND (Frill)
    { id = "OFFHAND_WISDOM",            slot = "OFFHAND", enchantID = 7661, spellID = 1219579, fallbackName = "Enchant Off-Hand - Wisdom (+6 Int, +5 Spirit)", source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_COMMERCE", stats = { INTELLECT = 6, SPIRIT = 5 } },

    -- SHIELD
    { id = "SHIELD_GREATER_STA",        slot = "SHIELD", enchantID = 929,  spellID = 20017, fallbackName = "Enchant Shield - Greater Stamina (+7 Stamina)",   source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { STAMINA = 7 } },
    { id = "SHIELD_LESSER_BLOCK",       slot = "SHIELD", enchantID = 863,  spellID = 13689, fallbackName = "Enchant Shield - Lesser Block (+2% Block)",       source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { BLOCK = 2 } },
    { id = "SHIELD_THORIUM_SPIKE",      slot = "SHIELD", enchantID = 1704, itemID  = 12645, isUtility = true, fallbackName = "Thorium Shield Spike (20-30 Thorns)",             source = "CORE", originKey = "ENCHANT_ORIGIN_BLACKSMITH", stats = {} },
    { id = "SHIELD_FROST_RES",          slot = "SHIELD", enchantID = 926,  spellID = 13933, fallbackName = "Enchant Shield - Frost Resistance (+8 Frost Res)",source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { FROST_RES = 8 } },
    { id = "SHIELD_GREATER_SPIRIT",     slot = "SHIELD", enchantID = 1890, spellID = 20016, fallbackName = "Enchant Shield - Greater Spirit (+7 Spirit)",     source = "CORE", originKey = "ENCHANT_ORIGIN_ENCHANTING", stats = { SPIRIT = 7 } },

    -- RANGED
    { id = "RANGED_BIZNICK",            slot = "RANGED", enchantID = 2523, itemID = 18283,  fallbackName = "Biznicks 247x128 Accurascope (+3% Hit)",          source = "MC",          originKey = "ENCHANT_ORIGIN_MC",          stats = { HIT = 3 } },
    { id = "RANGED_SAFT_SCOPE",         slot = "RANGED", enchantID = 8720, itemID = 279272, fallbackName = "SAF-T Ultra Precision Scope (+2% Crit)",          source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_ENGINEERING", stats = { CRIT = 2 } },
    { id = "RANGED_SNIPER_SCOPE",       slot = "RANGED", enchantID = 664,  itemID = 10548,  fallbackName = "Sniper Scope (+7 Damage)",                        source = "CORE",        originKey = "ENCHANT_ORIGIN_ENGINEERING", stats = { RANGED_HIT = 7 } },
    { id = "RANGED_DEADLY_SCOPE",       slot = "RANGED", enchantID = 663,  itemID = 10546,  fallbackName = "Deadly Scope (+5 Damage)",                        source = "CORE",        originKey = "ENCHANT_ORIGIN_ENGINEERING", stats = { RANGED_HIT = 5 } },
}

-- Leatherworking Armor Kits (applicable to Chest, Legs, Hands, Feet)
local ARMOR_KIT_SLOTS = { "CHEST", "LEGS", "HANDS", "FEET" }
local ARMOR_KIT_DEFS = {
    -- Classic Core
    { id = "KIT_LIGHT",           itemID = 2304,   enchantID = 15,   source = "CORE",        originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Light Armor Kit (+8 Armor, +1 Sta)",             stats = { ARMOR = 8, STAMINA = 1 } },
    { id = "KIT_MEDIUM",          itemID = 2313,   enchantID = 8481, source = "CORE",        originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Medium Armor Kit (+16 Armor, +2 Sta)",           stats = { ARMOR = 16, STAMINA = 2 } },
    { id = "KIT_HEAVY",           itemID = 4265,   enchantID = 8484, source = "CORE",        originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Heavy Armor Kit (+24 Armor, +3 Sta)",            stats = { ARMOR = 24, STAMINA = 3 } },
    { id = "KIT_THICK",           itemID = 8173,   enchantID = 8487, source = "CORE",        originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Thick Armor Kit (+32 Armor, +4 Sta)",            stats = { ARMOR = 32, STAMINA = 4 } },
    { id = "KIT_RUGGED",          itemID = 15564,  enchantID = 8490, source = "CORE",        originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Rugged Armor Kit (+40 Armor, +5 Sta)",           stats = { ARMOR = 40, STAMINA = 5 } },
    -- Molten Core
    { id = "KIT_CORE",            itemID = 18251,  enchantID = 2503, source = "MC",          originKey = "ENCHANT_ORIGIN_MC",             fallbackName = "Core Armor Kit (+3 Defense)",                    stats = { DEFENSE = 3 } },
    -- Forever
    { id = "KIT_MYSTIC_MEDIUM",   itemID = 252436, enchantID = 8482, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Mystic Medium Armor Kit (+16 Armor, +2 SP)",     stats = { ARMOR = 16, SPELL_DAMAGE = 2, HEALING = 2 } },
    { id = "KIT_FORCEFUL_MEDIUM", itemID = 252437, enchantID = 8483, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Forceful Medium Armor Kit (+16 Armor, +4 AP)",   stats = { ARMOR = 16, ATTACK_POWER = 4, RANGED_AP = 4 } },
    { id = "KIT_MYSTIC_HEAVY",    itemID = 252452, enchantID = 8485, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Mystic Heavy Armor Kit (+24 Armor, +4 SP)",      stats = { ARMOR = 24, SPELL_DAMAGE = 4, HEALING = 4 } },
    { id = "KIT_FORCEFUL_HEAVY",  itemID = 252453, enchantID = 8486, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Forceful Heavy Armor Kit (+24 Armor, +6 AP)",    stats = { ARMOR = 24, ATTACK_POWER = 6, RANGED_AP = 6 } },
    { id = "KIT_MYSTIC_THICK",    itemID = 252462, enchantID = 8489, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Mystic Thick Armor Kit (+32 Armor, +5 SP)",      stats = { ARMOR = 32, SPELL_DAMAGE = 5, HEALING = 5 } },
    { id = "KIT_FORCEFUL_THICK",  itemID = 252463, enchantID = 8488, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Forceful Thick Armor Kit (+32 Armor, +8 AP)",    stats = { ARMOR = 32, ATTACK_POWER = 8, RANGED_AP = 8 } },
    { id = "KIT_MYSTIC_RUGGED",   itemID = 252487, enchantID = 8492, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Mystic Rugged Armor Kit (+40 Armor, +6 SP)",     stats = { ARMOR = 40, SPELL_DAMAGE = 6, HEALING = 6 } },
    { id = "KIT_FORCEFUL_RUGGED", itemID = 252488, enchantID = 8491, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Forceful Rugged Armor Kit (+40 Armor, +10 AP)",  stats = { ARMOR = 40, ATTACK_POWER = 10, RANGED_AP = 10 } },
    { id = "KIT_WILD_LEATHER",    itemID = 279258, enchantID = 8719, source = "FOREVER_NEW", originKey = "ENCHANT_ORIGIN_LEATHERWORKING", fallbackName = "Wild Leather Armor Kit (+4 Def, +10 Sta)",       stats = { DEFENSE = 4, STAMINA = 10 } },
}
for _, slotKey in ipairs(ARMOR_KIT_SLOTS) do
    for _, kit in ipairs(ARMOR_KIT_DEFS) do
        local statsCopy = {}
        for k, v in pairs(kit.stats) do
            statsCopy[k] = v
        end
        Enchants.CATALOG[#Enchants.CATALOG + 1] = {
            id = slotKey .. "_" .. kit.id,
            slot = slotKey,
            enchantID = kit.enchantID,
            itemID = kit.itemID,
            fallbackName = kit.fallbackName,
            source = kit.source,
            originKey = kit.originKey,
            stats = statsCopy,
        }
    end
end

------------------------------------------------------------------------
-- Query, Localization & Cap-Delta Scoring API
------------------------------------------------------------------------

function Enchants:GetSlots()
    return self.SLOTS
end

function Enchants:GetSlotByEquipLoc(equipLoc)
    return SLOT_BY_EQUIPLOC[equipLoc]
end

function Enchants:GetByID(id)
    for _, entry in ipairs(self.CATALOG) do
        if entry.id == id then
            return entry
        end
    end
    return nil
end

function Enchants:IsEntryAvailable(entry)
    if not entry or not entry.source then
        return false
    end
    if self.ACTIVE_SOURCES[entry.source] ~= true then
        return false
    end
    -- Lowest-level defensive client API check (Plain-safe)
    if entry.spellID then
        if C_Spell and type(C_Spell.DoesSpellExist) == "function" then
            local ok, exists = pcall(C_Spell.DoesSpellExist, entry.spellID)
            if ok and ns.Plain(exists) == false then
                return false
            end
        elseif type(_G.GetSpellInfo) == "function" then
            local ok, sName = pcall(_G.GetSpellInfo, entry.spellID)
            if ok and not ns.PlainText(sName) then
                return false
            end
        end
    elseif entry.itemID then
        if C_Item and type(C_Item.DoesItemExistByID) == "function" then
            local ok, exists = pcall(C_Item.DoesItemExistByID, entry.itemID)
            if ok and ns.Plain(exists) == false then
                return false
            end
        end
    end
    return true
end

function Enchants:GetForSlot(slotKey, classToken)
    local out = {}
    for _, entry in ipairs(self.CATALOG) do
        if entry.slot == slotKey
            and self:IsEntryAvailable(entry)
            and (not entry.class or not classToken or entry.class == classToken) then
            out[#out + 1] = entry
        end
    end
    return out
end

function Enchants:GetForEquipLoc(equipLoc, classToken)
    local slotKey = SLOT_BY_EQUIPLOC[equipLoc]
    if not slotKey then
        return {}
    end
    return self:GetForSlot(slotKey, classToken)
end

local function IsRawClientSpellName(name)
    if not name or name == "" then
        return true
    end
    if name:find(" R%d+$") then
        return true
    end
    if name:find("^Item %+") or name:find("^Gegenstand %+") or name:find("^Objet %+") or name:find("^Objeto %+") then
        return true
    end
    return false
end

function Enchants:GetLocalizedName(entry)
    if not entry then
        return ""
    end
    if entry.nameKey and L[entry.nameKey] then
        return L[entry.nameKey]
    end
    if entry.itemID then
        local getItem = (C_Item and C_Item.GetItemInfo) or _G.GetItemInfo
        if type(getItem) == "function" then
            local ok, iName = pcall(getItem, entry.itemID)
            local plain = ok and ns.PlainText(iName)
            if plain and plain ~= "" then
                return plain
            end
        end
    end
    if entry.spellID then
        if C_Spell and C_Spell.GetSpellName then
            local ok, sName = pcall(C_Spell.GetSpellName, entry.spellID)
            local plain = ok and ns.PlainText(sName)
            if plain and not IsRawClientSpellName(plain) then
                return plain
            end
        elseif type(_G.GetSpellInfo) == "function" then
            local ok, sName = pcall(_G.GetSpellInfo, entry.spellID)
            local plain = ok and ns.PlainText(sName)
            if plain and not IsRawClientSpellName(plain) then
                return plain
            end
        end
    end
    return entry.fallbackName or entry.id
end

function Enchants:GetLocalizedOrigin(entry)
    if not entry then
        return ""
    end
    if entry.originKey and L[entry.originKey] then
        return L[entry.originKey]
    end
    return entry.origin or entry.source or ""
end

function Enchants:FormatStats(entry)
    if not entry then
        return ""
    end
    local labels = (ns.Parser and ns.Parser.statLabels) or {}
    local parts = {}
    if entry.stats then
        for statKey, val in pairs(entry.stats) do
            if type(val) == "number" and val ~= 0 then
                local lbl = (statKey == "MANA" and (L["Mana"] or "Mana")) or labels[statKey] or statKey
                parts[#parts + 1] = ("+%s %s"):format(ns.Format(val), lbl)
            end
        end
    end
    table.sort(parts)
    if #parts > 0 then
        return table.concat(parts, ", ")
    end
    if entry.isUtility then
        if entry.utilityText and entry.utilityText ~= "" then
            return entry.utilityText
        end
        if type(entry.fallbackName) == "string" then
            local paren = entry.fallbackName:match("%(([^%)]+)%)%s*$")
            if paren and paren ~= "" then
                return paren
            end
        end
    end
    return ""
end

local RESISTANCE_SCHOOLS = { "FIRE_RES", "FROST_RES", "NATURE_RES", "SHADOW_RES", "ARCANE_RES" }

function Enchants:ScoreEnchant(entry, scale)
    if not entry or not scale or not ns.Caps then
        return 0, 0, false
    end
    local hitVal = entry.stats and (entry.stats.RANGED_HIT or entry.stats.MELEE_HIT) or nil
    local manaAmount = entry.stats and entry.stats.MANA or 0
    local statsCopy = {}
    if entry.stats then
        for k, v in pairs(entry.stats) do
            if k == "ALL_RES" then
                if type(v) == "number" and v ~= 0 then
                    for _, schoolKey in ipairs(RESISTANCE_SCHOOLS) do
                        statsCopy[schoolKey] = (statsCopy[schoolKey] or 0) + v
                    end
                end
            elseif k ~= "MANA" and not (hitVal and (k == "MELEE_HIT" or k == "RANGED_HIT")) then
                -- Strip MELEE_HIT/RANGED_HIT when placed in virtualItem.hit; score flat MANA separately without Spell Crit inflation
                statsCopy[k] = v
            end
        end
    end
    local virtualItem = {
        id = 0,
        link = "",
        equipLoc = (entry.slot == "SHIELD" and "INVTYPE_SHIELD") or nil,
        stats = statsCopy,
        currentStats = statsCopy,
        hit = hitVal,
        ranged = (entry.slot == "RANGED"),
    }
    local res = ns.Caps:EvaluateItemDelta(virtualItem, {}, scale, { allowSelfSubtract = false })
    local effScore = res.totalScore or 0
    local rawScore = res.rawScore or 0
    if manaAmount and manaAmount ~= 0 then
        local cls = scale.class or ns.class
        if cls ~= "WARRIOR" and cls ~= "ROGUE" then
            local effW = ns.Caps:GetEffectiveWeights(scale)
            local manaW = effW and effW.MANA
            local manaEP
            if manaW and manaW ~= 0 then
                manaEP = manaAmount * manaW
            else
                -- Pure mana pool value without Crit scaling from Intellect (15 Mana/Int base; ~35% of Intellect value)
                manaEP = manaAmount * (((effW and effW.INTELLECT) or 0) / 15) * 0.35
            end
            effScore = effScore + manaEP
            rawScore = rawScore + manaEP
        end
    end
    return effScore, rawScore, res.anyCapped and true or false
end

local function IsSlotRelevantForScale(slotKey, scale)
    if not scale then
        return true
    end
    local ut = scale.unusableTypes or {}
    if slotKey == "SHIELD" then
        return not ut.IsShield
    elseif slotKey == "OFFHAND" then
        return not ut.IsFrill
    elseif slotKey == "WEAPON_2H" then
        if scale.hide2H then
            return false
        end
        return not (ut.Is2HAxe and ut.Is2HMace and ut.Is2HSword and ut.IsPolearm and ut.IsStaff)
    elseif slotKey == "WEAPON_1H" then
        if scale.hide1H then
            return false
        end
    elseif slotKey == "RANGED" then
        return not (ut.IsBow and ut.IsGun and ut.IsCrossbow)
    end
    return true
end

function Enchants:GetRecommendations(scale, topN, filterSlotKey)
    scale = scale or (ns.Scales and ns.Scales:GetSelected())
    if not scale then
        return {}
    end
    topN = topN or 3
    local cls = scale.class or ns.class
    local groups = {}

    for _, slotDef in ipairs(self.SLOTS) do
        if (not filterSlotKey or filterSlotKey == "ALL" or filterSlotKey == slotDef.key)
            and IsSlotRelevantForScale(slotDef.key, scale) then
            local list = self:GetForSlot(slotDef.key, cls)
            local scored = {}
            for _, entry in ipairs(list) do
                local eff, raw, anyCapped = self:ScoreEnchant(entry, scale)
                if eff > 0.01 or entry.isUtility then
                    scored[#scored + 1] = {
                        entry = entry,
                        name = self:GetLocalizedName(entry),
                        statsText = self:FormatStats(entry),
                        effectiveEP = eff,
                        rawEP = raw,
                        anyCapped = anyCapped,
                        isUtility = entry.isUtility or false,
                    }
                end
            end
            table.sort(scored, function(a, b)
                if math.abs(a.effectiveEP - b.effectiveEP) > 0.005 then
                    return a.effectiveEP > b.effectiveEP
                end
                if a.isUtility ~= b.isUtility then
                    return not a.isUtility
                end
                return (a.name or "") < (b.name or "")
            end)
            if #scored > 0 then
                local picks = {}
                local hasUtilityPick = false
                for i = 1, math.min(topN, #scored) do
                    picks[i] = scored[i]
                    if scored[i].isUtility then
                        hasUtilityPick = true
                    end
                end
                if not hasUtilityPick then
                    for i = math.min(topN, #scored) + 1, #scored do
                        if scored[i].isUtility then
                            picks[#picks + 1] = scored[i]
                            if not filterSlotKey or filterSlotKey == "ALL" then
                                break
                            end
                        end
                    end
                end
                groups[#groups + 1] = {
                    slotKey = slotDef.key,
                    slotLabel = L[slotDef.labelKey] or slotDef.labelKey,
                    items = picks,
                }
            end
        end
    end

    return groups
end
