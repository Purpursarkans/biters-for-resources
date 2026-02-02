-- Settings for Biters for Resources mod
-- Organized into logical groups with proper ordering

local config = require("config")

local order = config.SETTING_ORDER
local settings_bounds = config.SETTINGS

-- =============================================================================
-- Section A: General Settings
-- =============================================================================

-- Enable/disable modded resource auto-detection
data:extend{{
  type = "bool-setting",
  name = "biters-for-resources-auto-detect-resources",
  setting_type = "startup",
  default_value = true,
  order = order.GENERAL .. "-a"
}}

-- Enable/disable elite enemies
data:extend{{
  type = "bool-setting",
  name = "biters-for-resources-elite-enemies-enabled",
  setting_type = "startup",
  default_value = true,
  order = order.GENERAL .. "-b"
}}

-- Elite enemy spawn chance
data:extend{{
  type = "int-setting",
  name = "biters-for-resources-elite-spawn-chance",
  setting_type = "startup",
  default_value = config.DEFAULT_ELITE_SPAWN_CHANCE,
  minimum_value = settings_bounds.ELITE_CHANCE_MIN,
  maximum_value = settings_bounds.ELITE_CHANCE_MAX,
  order = order.GENERAL .. "-c"
}}

-- =============================================================================
-- Section B: Size Multipliers (existing settings, reorganized)
-- =============================================================================

for i, size in ipairs(config.BITER_SIZES) do
  data:extend{{
    type = "double-setting",
    name = "biters-for-resources-loot-scaling-" .. size,
    setting_type = "startup",
    default_value = settings_bounds.LOOT_SCALING_DEFAULT,
    minimum_value = settings_bounds.LOOT_SCALING_MIN,
    maximum_value = settings_bounds.LOOT_SCALING_MAX,
    order = order.SIZE_MULTIPLIERS .. "-" .. string.char(96 + i)  -- a, b, c, d
  }}
end

-- =============================================================================
-- Section C: Entity Type Multipliers
-- =============================================================================

data:extend{{
  type = "int-setting",
  name = "biters-for-resources-worm-multiplier",
  setting_type = "startup",
  default_value = config.DEFAULT_WORM_MULTIPLIER,
  minimum_value = settings_bounds.MULTIPLIER_MIN,
  maximum_value = settings_bounds.MULTIPLIER_MAX,
  order = order.ENTITY_TYPE_MULTIPLIERS .. "-a"
}}

data:extend{{
  type = "int-setting",
  name = "biters-for-resources-spawner-multiplier",
  setting_type = "startup",
  default_value = config.DEFAULT_SPAWNER_MULTIPLIER,
  minimum_value = settings_bounds.MULTIPLIER_MIN,
  maximum_value = settings_bounds.MULTIPLIER_MAX,
  order = order.ENTITY_TYPE_MULTIPLIERS .. "-b"
}}

-- =============================================================================
-- Section D: Per-Resource Multipliers
-- =============================================================================

local all_resources = {}
for _, res in ipairs(config.VANILLA_RESOURCES) do
  table.insert(all_resources, res)
end
table.insert(all_resources, "crude-oil")

for i, resource in ipairs(all_resources) do
  data:extend{{
    type = "double-setting",
    name = "biters-for-resources-" .. resource .. "-multiplier",
    setting_type = "startup",
    default_value = config.DEFAULT_RESOURCE_MULTIPLIER,
    minimum_value = settings_bounds.RESOURCE_MULTIPLIER_MIN,
    maximum_value = settings_bounds.RESOURCE_MULTIPLIER_MAX,
    order = order.RESOURCE_MULTIPLIERS .. "-" .. string.char(96 + i)
  }}
end

-- =============================================================================
-- Section E: Advanced Features (Runtime settings)
-- =============================================================================

-- Evolution bonus multiplier
data:extend{{
  type = "double-setting",
  name = "biters-for-resources-evolution-bonus-multiplier",
  setting_type = "runtime-global",
  default_value = config.DEFAULT_EVOLUTION_BONUS_MULTIPLIER,
  minimum_value = settings_bounds.EVOLUTION_BONUS_MIN,
  maximum_value = settings_bounds.EVOLUTION_BONUS_MAX,
  order = order.ADVANCED .. "-a"
}}

-- Enable distance-based loot bonus
data:extend{{
  type = "bool-setting",
  name = "biters-for-resources-distance-bonus-enabled",
  setting_type = "runtime-global",
  default_value = false,
  order = order.ADVANCED .. "-b"
}}

-- Distance bonus percentage per unit
data:extend{{
  type = "int-setting",
  name = "biters-for-resources-distance-bonus-percent",
  setting_type = "runtime-global",
  default_value = config.DEFAULT_DISTANCE_BONUS_PERCENT,
  minimum_value = settings_bounds.DISTANCE_BONUS_MIN,
  maximum_value = settings_bounds.DISTANCE_BONUS_MAX,
  order = order.ADVANCED .. "-c"
}}

-- Distance unit (tiles per bonus increment)
data:extend{{
  type = "int-setting",
  name = "biters-for-resources-distance-bonus-unit",
  setting_type = "runtime-global",
  default_value = config.DEFAULT_DISTANCE_BONUS_UNIT,
  minimum_value = settings_bounds.DISTANCE_UNIT_MIN,
  maximum_value = settings_bounds.DISTANCE_UNIT_MAX,
  order = order.ADVANCED .. "-d"
}}

-- Bonus drop chance
data:extend{{
  type = "int-setting",
  name = "biters-for-resources-bonus-drop-chance",
  setting_type = "runtime-global",
  default_value = config.DEFAULT_BONUS_DROP_CHANCE,
  minimum_value = settings_bounds.BONUS_DROP_CHANCE_MIN,
  maximum_value = settings_bounds.BONUS_DROP_CHANCE_MAX,
  order = order.ADVANCED .. "-e"
}}
