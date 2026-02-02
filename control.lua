-- Biters for Resources - Runtime control script
-- Handles evolution-based loot bonus, distance-based loot bonus, bonus drops, and kill statistics

-- =============================================================================
-- Global State Initialization
-- =============================================================================

local function initialize_storages()
  -- Kill statistics
  if not storage.bfr_stats then
    storage.bfr_stats = {
      kills_by_resource = {},
      resources_gained = {},
      total_kills = 0,
      session_start = game.tick
    }
  end

  -- Bonus drop item cache (validated at runtime)
  if not storage.bfr_valid_bonus_items then
    storage.bfr_valid_bonus_items = nil  -- Will be populated on first use
  end
end

-- =============================================================================
-- Settings Cache
-- =============================================================================

local settings_cache = {}

local function refresh_settings_cache()
  settings_cache.evolution_bonus = settings.global["biters-for-resources-evolution-bonus-multiplier"].value
  settings_cache.distance_enabled = settings.global["biters-for-resources-distance-bonus-enabled"].value
  settings_cache.distance_percent = settings.global["biters-for-resources-distance-bonus-percent"].value
  settings_cache.distance_unit = settings.global["biters-for-resources-distance-bonus-unit"].value
  settings_cache.bonus_drop_chance = settings.global["biters-for-resources-bonus-drop-chance"].value
end

-- =============================================================================
-- Bonus Drop System
-- =============================================================================

-- Bonus drop items configuration (from config.lua but validated at runtime)
local BONUS_DROP_ITEMS = {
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

local function get_valid_bonus_items()
  if storage.bfr_valid_bonus_items then
    return storage.bfr_valid_bonus_items
  end

  storage.bfr_valid_bonus_items = {}
  local total_weight = 0

  for _, item_data in pairs(BONUS_DROP_ITEMS) do
    local item_name = item_data[1]
    -- In Factorio 2.0, use prototypes.item instead of game.item_prototypes
    if prototypes.item[item_name] then
      table.insert(storage.bfr_valid_bonus_items, {
        name = item_name,
        weight = item_data[2],
        min_count = item_data[3],
        max_count = item_data[4]
      })
      total_weight = total_weight + item_data[2]
    end
  end

  -- Store total weight for weighted random selection
  storage.bfr_bonus_total_weight = total_weight

  return storage.bfr_valid_bonus_items
end

local function get_random_bonus_item()
  local valid_items = get_valid_bonus_items()
  if #valid_items == 0 then
    return nil
  end

  local roll = math.random() * storage.bfr_bonus_total_weight
  local cumulative = 0

  for _, item in pairs(valid_items) do
    cumulative = cumulative + item.weight
    if roll <= cumulative then
      local count = math.random(item.min_count, item.max_count)
      return {name = item.name, count = count}
    end
  end

  -- Fallback (shouldn't happen)
  local item = valid_items[#valid_items]
  return {name = item.name, count = math.random(item.min_count, item.max_count)}
end

-- =============================================================================
-- Loot Bonus Calculations
-- =============================================================================

-- Calculate evolution-based bonus multiplier
-- In Factorio 2.0, evolution is per-surface, not per-force
local function get_evolution_bonus(force, surface)
  if settings_cache.evolution_bonus <= 0 then
    return 1
  end
  local evolution = 0
  if force and surface then
    evolution = force.get_evolution_factor(surface) or 0
  end
  return 1 + (evolution * settings_cache.evolution_bonus)
end

-- Calculate distance-based bonus multiplier
local function get_distance_bonus(position)
  if not settings_cache.distance_enabled or settings_cache.distance_percent <= 0 then
    return 1
  end

  local distance = math.sqrt(position.x * position.x + position.y * position.y)
  local units = math.floor(distance / settings_cache.distance_unit)
  return 1 + (units * settings_cache.distance_percent / 100)
end

-- =============================================================================
-- Entity Name Parsing
-- =============================================================================

-- Parse resource name from entity name (e.g., "small-biter-iron-ore" -> "iron-ore")
-- Entity naming format: {size}-{type}-[elite-]{resource}
local function get_resource_from_entity(entity_name)
  -- Check for elite variant first (e.g., "small-biter-elite-iron-ore")
  local elite_resource = entity_name:match("%-elite%-(.+)$")
  if elite_resource then
    return elite_resource
  end

  -- Check for normal variant
  -- Match resource after base enemy name patterns
  local patterns = {
    "^small%-biter%-(.+)$",
    "^medium%-biter%-(.+)$",
    "^big%-biter%-(.+)$",
    "^behemoth%-biter%-(.+)$",
    "^small%-spitter%-(.+)$",
    "^medium%-spitter%-(.+)$",
    "^big%-spitter%-(.+)$",
    "^behemoth%-spitter%-(.+)$",
    "^small%-worm%-turret%-(.+)$",
    "^medium%-worm%-turret%-(.+)$",
    "^big%-worm%-turret%-(.+)$",
    "^behemoth%-worm%-turret%-(.+)$",
    "^biter%-spawner%-(.+)$",
    "^spitter%-spawner%-(.+)$"
  }

  for _, pattern in pairs(patterns) do
    local resource = entity_name:match(pattern)
    if resource then
      return resource
    end
  end

  return nil
end

-- Check if entity is a resource-dropping enemy
local function is_resource_enemy(entity_name)
  return get_resource_from_entity(entity_name) ~= nil
end

-- =============================================================================
-- Statistics Tracking
-- =============================================================================

local function track_kill(resource_name)
  local stats = storage.bfr_stats

  stats.total_kills = stats.total_kills + 1

  if not stats.kills_by_resource[resource_name] then
    stats.kills_by_resource[resource_name] = 0
  end
  stats.kills_by_resource[resource_name] = stats.kills_by_resource[resource_name] + 1
end

local function track_resources_gained(resource_name, amount)
  local stats = storage.bfr_stats

  if not stats.resources_gained[resource_name] then
    stats.resources_gained[resource_name] = 0
  end
  stats.resources_gained[resource_name] = stats.resources_gained[resource_name] + amount
end

-- =============================================================================
-- Entity Death Handler
-- =============================================================================

local function on_entity_died(event)
  local entity = event.entity
  if not entity or not entity.valid then
    return
  end

  local entity_name = entity.name

  -- Check if this is a resource enemy
  if not is_resource_enemy(entity_name) then
    return
  end

  local resource_name = get_resource_from_entity(entity_name)
  if not resource_name then
    return
  end

  -- Track kill statistics
  track_kill(resource_name)

  -- Get the position, force, and surface for bonus calculations
  local position = entity.position
  local force = entity.force
  local surface = entity.surface

  -- Calculate total bonus multiplier
  local evolution_bonus = get_evolution_bonus(force, surface)
  local distance_bonus = get_distance_bonus(position)
  local total_bonus = evolution_bonus * distance_bonus

  -- Apply bonus to loot if any bonus is active
  -- In Factorio 2.0, event.loot IS the inventory directly
  -- get_contents() returns array of {name, count, quality} in 2.0
  local loot = event.loot
  if total_bonus > 1 and loot and loot.valid then
    local contents = loot.get_contents()
    for _, item in pairs(contents) do
      local item_name = item.name
      local count = item.count
      local bonus_count = math.floor(count * (total_bonus - 1))
      if bonus_count > 0 then
        loot.insert({name = item_name, count = bonus_count, quality = item.quality})
        track_resources_gained(resource_name, bonus_count)
      end
      -- Track base resources too
      track_resources_gained(resource_name, count)
    end
  else
    -- Just track base loot
    if loot and loot.valid then
      local contents = loot.get_contents()
      for _, item in pairs(contents) do
        track_resources_gained(resource_name, item.count)
      end
    end
  end

  -- Bonus drop chance
  if settings_cache.bonus_drop_chance > 0 and math.random(100) <= settings_cache.bonus_drop_chance then
    local bonus_item = get_random_bonus_item()
    if bonus_item and loot and loot.valid then
      loot.insert(bonus_item)
    end
  end
end

-- =============================================================================
-- Console Commands
-- =============================================================================

local function format_number(num)
  if num >= 1000000 then
    return string.format("%.2fM", num / 1000000)
  elseif num >= 1000 then
    return string.format("%.2fK", num / 1000)
  else
    return tostring(math.floor(num))
  end
end

local function format_time(ticks)
  local seconds = math.floor(ticks / 60)
  local minutes = math.floor(seconds / 60)
  local hours = math.floor(minutes / 60)

  if hours > 0 then
    return string.format("%dh %dm", hours, minutes % 60)
  elseif minutes > 0 then
    return string.format("%dm %ds", minutes, seconds % 60)
  else
    return string.format("%ds", seconds)
  end
end

local function cmd_bfr_stats(command)
  local player = game.get_player(command.player_index)
  if not player then
    return
  end

  local stats = storage.bfr_stats
  local session_time = format_time(game.tick - stats.session_start)

  player.print("=== Biters for Resources Statistics ===")
  player.print(string.format("Session time: %s", session_time))
  player.print(string.format("Total kills: %s", format_number(stats.total_kills)))
  player.print("")

  -- Kills by resource
  player.print("Kills by resource:")
  local sorted_resources = {}
  for resource, _ in pairs(stats.kills_by_resource) do
    table.insert(sorted_resources, resource)
  end
  table.sort(sorted_resources)

  for _, resource in pairs(sorted_resources) do
    local kills = stats.kills_by_resource[resource] or 0
    local gained = stats.resources_gained[resource] or 0
    player.print(string.format("  %s: %s kills, %s resources", resource, format_number(kills), format_number(gained)))
  end

  if #sorted_resources == 0 then
    player.print("  No kills recorded yet.")
  end

  player.print("")
  player.print("Current bonuses:")
  local current_evolution = player.force.get_evolution_factor(player.surface) or 0
  player.print(string.format("  Evolution bonus: %.0f%% (at %.1f%% evolution)",
    (get_evolution_bonus(player.force, player.surface) - 1) * 100,
    current_evolution * 100))

  if settings_cache.distance_enabled then
    player.print(string.format("  Distance bonus: +%d%% per %d tiles from spawn",
      settings_cache.distance_percent, settings_cache.distance_unit))
  else
    player.print("  Distance bonus: Disabled")
  end

  if settings_cache.bonus_drop_chance > 0 then
    player.print(string.format("  Bonus drop chance: %d%%", settings_cache.bonus_drop_chance))
  else
    player.print("  Bonus drops: Disabled")
  end
end

local function cmd_bfr_reset_stats(command)
  local player = game.get_player(command.player_index)
  if not player then
    return
  end

  storage.bfr_stats = {
    kills_by_resource = {},
    resources_gained = {},
    total_kills = 0,
    session_start = game.tick
  }

  player.print("Biters for Resources statistics have been reset.")
end

-- =============================================================================
-- Event Handlers
-- =============================================================================

local function on_init()
  initialize_storages()
  refresh_settings_cache()
end

local function on_load()
  -- Settings cache must be refreshed on load
  refresh_settings_cache()
end

local function on_configuration_changed(data)
  initialize_storages()
  refresh_settings_cache()

  -- Invalidate bonus item cache in case items were added/removed
  storage.bfr_valid_bonus_items = nil
end

local function on_runtime_mod_setting_changed(event)
  if event.setting:find("biters%-for%-resources") then
    refresh_settings_cache()
  end
end

-- =============================================================================
-- Event Registration
-- =============================================================================

script.on_init(on_init)
script.on_load(on_load)
script.on_configuration_changed(on_configuration_changed)

script.on_event(defines.events.on_runtime_mod_setting_changed, on_runtime_mod_setting_changed)
script.on_event(defines.events.on_entity_died, on_entity_died)

-- Register console commands
commands.add_command("bfr-stats", {"command-description.bfr-stats"}, cmd_bfr_stats)
commands.add_command("bfr-reset-stats", {"command-description.bfr-reset-stats"}, cmd_bfr_reset_stats)
