-- Centralized configuration constants for Biters for Resources mod
-- This file contains all magic numbers and configurable values

local config = {}

-- Enemy sizes available in vanilla Factorio
config.BITER_SIZES = {"small", "medium", "big", "behemoth"}

-- Base loot amounts (before scaling)
config.BASE_LOOT_MIN = 2
config.BASE_LOOT_MAX = 5

-- Default entity type multipliers
config.DEFAULT_WORM_MULTIPLIER = 15
config.DEFAULT_SPAWNER_MULTIPLIER = 50

-- Spawner loot range multiplier (min = multiplier, max = multiplier * 3)
config.SPAWNER_LOOT_RANGE_FACTOR = 3

-- Default elite enemy settings
config.DEFAULT_ELITE_SPAWN_CHANCE = 5  -- percentage
config.ELITE_HP_MULTIPLIER = 3
config.ELITE_DAMAGE_MULTIPLIER = 3
config.ELITE_LOOT_MULTIPLIER = 5

-- Elite enemy visual tint modifier (makes them brighter/glowing)
config.ELITE_TINT = {r = 1.3, g = 1.3, b = 1.3, a = 1}

-- Default runtime bonus settings
config.DEFAULT_EVOLUTION_BONUS_MULTIPLIER = 0.5  -- 50% bonus at max evolution
config.DEFAULT_DISTANCE_BONUS_PERCENT = 10  -- +10% per distance unit
config.DEFAULT_DISTANCE_BONUS_UNIT = 1000  -- tiles per bonus unit

-- Bonus drop settings
config.DEFAULT_BONUS_DROP_CHANCE = 5  -- percentage

-- Vanilla resources that are always processed
config.VANILLA_RESOURCES = {
  "iron-ore",
  "copper-ore",
  "stone",
  "coal",
  "uranium-ore"
}

-- Default per-resource multipliers (all 1.0 by default)
config.DEFAULT_RESOURCE_MULTIPLIER = 1.0

-- Settings bounds
config.SETTINGS = {
  LOOT_SCALING_MIN = 0.5,
  LOOT_SCALING_MAX = 100,
  LOOT_SCALING_DEFAULT = 1,

  MULTIPLIER_MIN = 1,
  MULTIPLIER_MAX = 100,

  RESOURCE_MULTIPLIER_MIN = 0.1,
  RESOURCE_MULTIPLIER_MAX = 10,

  ELITE_CHANCE_MIN = 0,
  ELITE_CHANCE_MAX = 100,

  EVOLUTION_BONUS_MIN = 0,
  EVOLUTION_BONUS_MAX = 5,

  DISTANCE_BONUS_MIN = 0,
  DISTANCE_BONUS_MAX = 100,

  DISTANCE_UNIT_MIN = 100,
  DISTANCE_UNIT_MAX = 10000,

  BONUS_DROP_CHANCE_MIN = 0,
  BONUS_DROP_CHANCE_MAX = 100
}

-- Setting order prefixes for organization
config.SETTING_ORDER = {
  GENERAL = "a",
  SIZE_MULTIPLIERS = "b",
  ENTITY_TYPE_MULTIPLIERS = "c",
  RESOURCE_MULTIPLIERS = "d",
  ADVANCED = "e"
}

-- Graphics configuration
config.GRAPHICS = {
  ENEMY_DECAL_COUNT = 8,
  ENEMY_DECAL_T_COUNT = 8,
  SHROOM_DECAL_COUNT = 16
}

-- Decal picture data (dimensions and shifts for each variant)
-- These values come from the original graphics.lua hardcoded arrays
config.ENEMY_DECAL_PICTURES = {
  {width = 508, height = 364, shift = {0, 0}, hr_width = 1016, hr_height = 726, hr_shift = {0, 0}},
  {width = 494, height = 316, shift = {-8, 24}, hr_width = 998, hr_height = 722, hr_shift = {-4, 1}},
  {width = 508, height = 360, shift = {0, 0}, hr_width = 1014, hr_height = 718, hr_shift = {0, 0}},
  {width = 508, height = 360, shift = {0, -2}, hr_width = 1010, hr_height = 718, hr_shift = {1, 0}},
  {width = 422, height = 362, shift = {4, 0}, hr_width = 862, hr_height = 722, hr_shift = {4, 0}},
  {width = 456, height = 292, shift = {16, -2}, hr_width = 920, hr_height = 578, hr_shift = {14, -1}},
  {width = 482, height = 322, shift = {4, 14}, hr_width = 968, hr_height = 708, hr_shift = {3, -2}},
  {width = 508, height = 360, shift = {0, 0}, hr_width = 1016, hr_height = 722, hr_shift = {0, -1}}
}

config.ENEMY_DECAL_T_PICTURES = {
  {width = 508, height = 360, shift = {0, -2}, hr_width = 1016, hr_height = 720, hr_shift = {0, -2}},
  {width = 470, height = 288, shift = {-4, 22}, hr_width = 936, hr_height = 570, hr_shift = {-3, 23}},
  {width = 422, height = 272, shift = {-42, 22}, hr_width = 848, hr_height = 540, hr_shift = {-43, 23}},
  {width = 484, height = 344, shift = {4, -6}, hr_width = 968, hr_height = 690, hr_shift = {4, -7}},
  {width = 402, height = 360, shift = {6, -2}, hr_width = 800, hr_height = 720, hr_shift = {7, -2}},
  {width = 426, height = 250, shift = {16, 2}, hr_width = 846, hr_height = 496, hr_shift = {17, 3}},
  {width = 458, height = 300, shift = {6, 10}, hr_width = 916, hr_height = 602, hr_shift = {6, 9}},
  {width = 504, height = 358, shift = {2, -4}, hr_width = 1004, hr_height = 710, hr_shift = {3, -3}}
}

config.SHROOM_DECAL_PICTURES = {
  {width = 166, height = 88, shift = {-12, -10}, hr_width = 334, hr_height = 206, hr_shift = {-13, -1}},
  {width = 128, height = 94, shift = {12, 6}, hr_width = 256, hr_height = 182, hr_shift = {12, 7}},
  {width = 204, height = 96, shift = {-8, -2}, hr_width = 406, hr_height = 194, hr_shift = {-8, -3}},
  {width = 216, height = 96, shift = {6, 8}, hr_width = 432, hr_height = 220, hr_shift = {6, 1}},
  {width = 184, height = 102, shift = {-12, 8}, hr_width = 368, hr_height = 206, hr_shift = {-12, 7}},
  {width = 170, height = 102, shift = {24, 2}, hr_width = 340, hr_height = 200, hr_shift = {24, 3}},
  {width = 162, height = 108, shift = {24, 2}, hr_width = 326, hr_height = 214, hr_shift = {23, 2}},
  {width = 168, height = 98, shift = {20, 8}, hr_width = 336, hr_height = 190, hr_shift = {20, 9}},
  {width = 192, height = 104, shift = {-12, 0}, hr_width = 386, hr_height = 206, hr_shift = {-12, 1}},
  {width = 138, height = 78, shift = {8, -12}, hr_width = 278, hr_height = 150, hr_shift = {8, -11}},
  {width = 182, height = 100, shift = {2, -2}, hr_width = 364, hr_height = 204, hr_shift = {2, -3}},
  {width = 192, height = 104, shift = {22, 4}, hr_width = 378, hr_height = 206, hr_shift = {23, 5}},
  {width = 160, height = 108, shift = {-4, 4}, hr_width = 320, hr_height = 220, hr_shift = {-4, 3}},
  {width = 158, height = 82, shift = {32, 10}, hr_width = 318, hr_height = 160, hr_shift = {31, 11}},
  {width = 186, height = 104, shift = {24, 6}, hr_width = 368, hr_height = 206, hr_shift = {25, 6}},
  {width = 208, height = 112, shift = {-6, 0}, hr_width = 410, hr_height = 222, hr_shift = {-5, 0}}
}

-- Bonus drop items (checked at runtime for existence)
config.BONUS_DROP_ITEMS = {
  -- {item_name, weight, min_count, max_count}
  {"coin", 10, 1, 5},
  {"automation-science-pack", 5, 1, 2},
  {"logistic-science-pack", 3, 1, 2},
  {"iron-plate", 15, 5, 20},
  {"copper-plate", 15, 5, 20},
  {"steel-plate", 10, 2, 10},
  {"electronic-circuit", 8, 2, 8},
  {"advanced-circuit", 4, 1, 4},
  {"processing-unit", 2, 1, 2},
  {"battery", 5, 1, 5},
  {"explosives", 8, 5, 15},
  {"sulfur", 10, 5, 15}
}

return config
