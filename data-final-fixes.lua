-- Biters for Resources - Final fixes phase
-- Removes resource autoplace (after other mods have loaded)
-- Adds tips-and-tricks entries for in-game wiki/tutorial

local config = require("__biters-for-resources__/config")

-- =============================================================================
-- Remove Resource Autoplace
-- =============================================================================
-- This is done in final-fixes to allow other mods to access resource autoplace
-- during their data phase.

-- In Factorio 2.0 with Space Age, we can't remove autoplace completely
-- because planet definitions reference these resources.
-- Instead, we set probability_expression to 0 to prevent spawning on Nauvis.
-- (Resources on other planets are unaffected by this mod)

local function disable_resource_autoplace(resource_name)
  local resource = data.raw.resource[resource_name]
  if resource and resource.autoplace then
    -- Set probability_expression directly to 0 (simplest approach)
    resource.autoplace.probability_expression = 0
  end
end

for _, resource_name in ipairs(config.VANILLA_RESOURCES) do
  disable_resource_autoplace(resource_name)
end

-- Crude oil
disable_resource_autoplace("crude-oil")

-- Disable autoplace for any auto-detected modded resources
local auto_detect_resources = settings.startup["biters-for-resources-auto-detect-resources"].value
if auto_detect_resources then
  local vanilla_set = {}
  for _, name in ipairs(config.VANILLA_RESOURCES) do
    vanilla_set[name] = true
  end
  vanilla_set["crude-oil"] = true

  for name, resource in pairs(data.raw.resource) do
    if resource.minable
       and resource.minable.result
       and resource.autoplace
       and not vanilla_set[name]
       and data.raw.item[resource.minable.result]
    then
      disable_resource_autoplace(name)
    end
  end
end

-- =============================================================================
-- Tips and Tricks
-- =============================================================================

-- Create a tips-and-tricks category for this mod
data:extend{
  {
    type = "tips-and-tricks-item-category",
    name = "biters-for-resources",
    order = "z-bfr"
  }
}

-- Main introduction tip
data:extend{
  {
    type = "tips-and-tricks-item",
    name = "bfr-introduction",
    category = "biters-for-resources",
    order = "a",
    is_title = true,
    starting_status = "unlocked",
    trigger = {
      type = "time-elapsed",
      ticks = 60 * 5  -- Show after 5 seconds
    }
  }
}

-- Elite enemies tip
data:extend{
  {
    type = "tips-and-tricks-item",
    name = "bfr-elite-enemies",
    category = "biters-for-resources",
    order = "b",
    indent = 1,
    starting_status = "unlocked",
    dependencies = {"bfr-introduction"}
  }
}

-- Loot bonuses tip
data:extend{
  {
    type = "tips-and-tricks-item",
    name = "bfr-loot-bonuses",
    category = "biters-for-resources",
    order = "c",
    indent = 1,
    starting_status = "unlocked",
    dependencies = {"bfr-introduction"}
  }
}

-- Statistics tip
data:extend{
  {
    type = "tips-and-tricks-item",
    name = "bfr-statistics",
    category = "biters-for-resources",
    order = "d",
    indent = 1,
    starting_status = "unlocked",
    dependencies = {"bfr-introduction"}
  }
}
