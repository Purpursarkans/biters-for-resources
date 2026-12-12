-- Biters for Resources - Main data phase (Factorio 2.0 compatible)
-- Creates resource-dropping enemy variants to replace resource patches

local util = require("__core__/lualib/util")
local config = require("__biters-for-resources-rebalanced-and-extended-fork__/config")
local graphics = require("__biters-for-resources-rebalanced-and-extended-fork__/graphics")
local enemy_autoplace = require("__base__/prototypes/entity/enemy-autoplace-utils")

-- =============================================================================
-- Settings Loading
-- =============================================================================

local biter_sizes = config.BITER_SIZES

-- Load size-based loot scaling settings
local loot_scaling = {}
for _, size in pairs(biter_sizes) do
  loot_scaling[size] = settings.startup["biters-for-resources-loot-scaling-" .. size].value
end

-- Load entity type multipliers
local worm_multiplier = settings.startup["biters-for-resources-worm-multiplier"].value
local spawner_multiplier = settings.startup["biters-for-resources-spawner-multiplier"].value

-- Load feature flags
local elite_enemies_enabled = settings.startup["biters-for-resources-elite-enemies-enabled"].value
local elite_spawn_chance = settings.startup["biters-for-resources-elite-spawn-chance"].value
local auto_detect_resources = settings.startup["biters-for-resources-auto-detect-resources"].value

-- Per-resource multipliers (loaded dynamically)
local resource_multipliers = {}

-- Function to get resource multiplier (with fallback for modded resources)
local function get_resource_multiplier(resource_name)
  if resource_multipliers[resource_name] then
    return resource_multipliers[resource_name]
  end
  local setting_name = "biters-for-resources-" .. resource_name .. "-multiplier"
  if settings.startup[setting_name] then
    resource_multipliers[resource_name] = settings.startup[setting_name].value
    return resource_multipliers[resource_name]
  end
  return config.DEFAULT_RESOURCE_MULTIPLIER
end

-- =============================================================================
-- Loot Generation Functions
-- =============================================================================

-- Create loot table for a unit (biter/spitter)
local function make_loot(item_name, size, entity_multiplier, resource_name)
  local res_mult = get_resource_multiplier(resource_name or item_name)
  local count_min = math.max(1, math.floor(config.BASE_LOOT_MIN * loot_scaling[size] * entity_multiplier * res_mult))
  local count_max = math.max(1, math.floor(config.BASE_LOOT_MAX * loot_scaling[size] * entity_multiplier * res_mult))
  return {{type = "item", name = item_name, independent_probability = 1, amount_min = count_min, amount_max = count_max}}
end

-- Create loot table for spawners (uses spawner multiplier and scaling)
local function make_spawner_loot(item_name, resource_name)
  local res_mult = get_resource_multiplier(resource_name or item_name)
  -- Apply all four size scalings averaged, then spawner multiplier
  local avg_scaling = 0
  for _, size in pairs(biter_sizes) do
    avg_scaling = avg_scaling + loot_scaling[size]
  end
  avg_scaling = avg_scaling / #biter_sizes

  local count_min = math.max(1, math.floor(spawner_multiplier * avg_scaling * res_mult))
  local count_max = math.max(1, math.floor(count_min * config.SPAWNER_LOOT_RANGE_FACTOR))
  return {{type = "item", name = item_name, independent_probability = 1, amount_min = count_min, amount_max = count_max}}
end

-- =============================================================================
-- Icon Generation
-- =============================================================================

local function make_resource_icon(original, item_name)
  local filename = "__base__/graphics/icons/" .. item_name .. ".png"
  local icon_size = 64

  -- Crude oil uses fluid icon instead of barrel icon for simplicity
  if item_name == "variant-crude-oil-barrel" then
    filename = "__base__/graphics/icons/fluid/crude-oil.png"
  elseif data.raw.item[item_name] then
    local item_proto = data.raw.item[item_name]
    if item_proto.icon then
      filename = item_proto.icon
      icon_size = item_proto.icon_size or 64
    elseif item_proto.icons and item_proto.icons[1] and item_proto.icons[1].icon then
      filename = item_proto.icons[1].icon
      icon_size = item_proto.icons[1].icon_size or item_proto.icon_size or 64
    end
  end

  -- Масштабируем иконку ресурса так, чтобы она всегда занимала 16x16 пикселей в углу иконки кусаки
  local scale = 16 / icon_size

  return {
    {icon = original},
    {icon = filename, scale = scale, shift = {-8, 8}, icon_size = icon_size}
  }
end


-- =============================================================================
-- Elite Enemy Functions
-- =============================================================================

-- Apply elite modifications to an entity
local function apply_elite_stats(entity, is_turret)
  -- Increase health
  if entity.max_health then
    entity.max_health = entity.max_health * config.ELITE_HP_MULTIPLIER
  end

  -- Increase damage for units
  if not is_turret and entity.attack_parameters then
    local attack = entity.attack_parameters
    if attack.ammo_type and attack.ammo_type.action then
      for _, action in pairs(attack.ammo_type.action) do
        if action.action_delivery then
          for _, delivery in pairs(action.action_delivery) do
            if delivery.target_effects then
              for _, effect in pairs(delivery.target_effects) do
                if effect.damage then
                  effect.damage.amount = effect.damage.amount * config.ELITE_DAMAGE_MULTIPLIER
                end
              end
            end
          end
        end
      end
    end
  end

  -- Apply visual tint modification (brighter/glowing effect)
  local elite_tint = {r = 1.0, g = 0.85, b = 0.2, a = 1.0} -- Яркий золотистый оттенок
  local function recolor_animation(anim)
    if not anim then return end
    if anim.layers then
      for i, layer in pairs(anim.layers) do
        -- Перекрашиваем только второй слой (маску панциря) или основной слой, не трогая тень
        if not layer.draw_as_shadow and i == 2 then
          layer.apply_runtime_tint = false
          layer.tint = elite_tint
        end
      end
    end
  end

  recolor_animation(entity.run_animation)
  if entity.attack_parameters and entity.attack_parameters.animation then
    recolor_animation(entity.attack_parameters.animation)
  end
end
-- Multiply loot amounts for elite enemies
local function make_elite_loot(base_loot)
  local elite_loot = util.copy(base_loot)
  for _, loot_entry in pairs(elite_loot) do
    loot_entry.amount_min = loot_entry.amount_min * config.ELITE_LOOT_MULTIPLIER
    loot_entry.amount_max = loot_entry.amount_max * config.ELITE_LOOT_MULTIPLIER
  end
  return elite_loot
end


-- =============================================================================
-- Unit Creation Functions
-- =============================================================================

local function make_unit_copy(map_color, item_name, size, type, resource_name, is_elite)
  local enemy = util.copy(data.raw.unit[size .. "-" .. type])
  local name_suffix = is_elite and "-elite-" or "-"

  enemy.localised_name = is_elite
    and {"entity-name.elite-biter-for-resources", {"entity-name." .. size .. "-" .. type}, {"entity-name." .. item_name}}
    or {"entity-name.biter-for-resources", {"entity-name." .. enemy.name}, {"entity-name." .. item_name}}
  enemy.name = enemy.name .. name_suffix .. item_name
  enemy.enemy_map_color = map_color
  enemy.loot = make_loot(item_name, size, 1, resource_name)
  enemy.icons = make_resource_icon(enemy.icon, item_name)
  enemy.icon = nil

  if is_elite then
    apply_elite_stats(enemy, false)
    enemy.loot = make_elite_loot(enemy.loot)
  end

  data:extend{enemy}
end

local function make_resource_units(map_color, item_name, enemy_type, resource_name)
  for _, size in pairs(biter_sizes) do
    make_unit_copy(map_color, item_name, size, enemy_type, resource_name, false)
    -- Create elite variant if enabled
    if elite_enemies_enabled and elite_spawn_chance > 0 then
      make_unit_copy(map_color, item_name, size, enemy_type, resource_name, true)
    end
  end
end

-- =============================================================================
-- Noise Expression for Resource-Based Spawning
-- =============================================================================

-- Counter for unique expression names
local expression_counter = 1

-- Create a probability expression string for resource-based enemy placement
local function create_resource_expression(resource_name, resource)
  -- Get the resource's probability expression
  local prob_expr = nil
  if resource.autoplace and resource.autoplace.probability_expression then
    prob_expr = resource.autoplace.probability_expression
  end

  if type(prob_expr) == "string" then
    -- Return the actual expression string for use in autoplace
    -- Use the resource's probability directly (no cap) so all resource types spawn
    return prob_expr
  else
    -- Fallback: use vanilla enemy placement
    return "enemy_autoplace_base(0, 6)"
  end
end

-- =============================================================================
-- Worm Creation
-- =============================================================================

-- Worm tier order for autoplace (matches vanilla progression)
local worm_tiers = {
  small = 0,
  medium = 1,
  big = 2,
  behemoth = 3
}

local function make_worm_copy(resource, item_name, size, resource_name, expr_name)
  local worm = util.copy(data.raw.turret[size .. "-worm-turret"])
  worm.localised_name = {"entity-name.biter-for-resources", {"entity-name." .. worm.name}, {"entity-name." .. item_name}}
  worm.name = worm.name .. "-" .. item_name
  worm.enemy_map_color = resource.map_color
  worm.loot = make_loot(item_name, size, worm_multiplier, resource_name)
  worm.icons = make_resource_icon(worm.icon, item_name)
  worm.icon = nil
  worm.autoplace = nil

  -- Keep original autoplace to preserve tier-based spawning (small near spawn, behemoth far away)
  -- The original worm's autoplace already has the correct distance/evolution requirements

  if worm.spawn_decoration and #worm.spawn_decoration >= 4 then
    worm.spawn_decoration[2].decorative = "shroom-decal-" .. item_name
    worm.spawn_decoration[3].decorative = "enemy-decal-" .. item_name
    worm.spawn_decoration[4].decorative = "enemy-decal-transparent-" .. item_name
  end

  data:extend{worm}
end




-- =============================================================================
-- Spawner Creation
-- =============================================================================

local function make_spawner_copy(resource, item_name, enemy_type, resource_name, expr_name)
  local spawner = util.copy(data.raw["unit-spawner"][enemy_type .. "-spawner"])
  spawner.localised_name = {"entity-name.biter-for-resources", {"entity-name." .. spawner.name}, {"entity-name." .. item_name}}
  spawner.name = spawner.name .. "-" .. item_name
  spawner.enemy_map_color = resource.map_color
  spawner.loot = make_spawner_loot(item_name, resource_name)
  spawner.icons = make_resource_icon(spawner.icon, item_name)
  spawner.icon = nil

  -- Update unit spawn definitions to use resource variants
  for _, UnitSpawnDefinition in pairs(spawner.result_units) do
    UnitSpawnDefinition[1] = UnitSpawnDefinition[1] .. "-" .. item_name
  end

  -- Add elite units to spawner if enabled
  if elite_enemies_enabled and elite_spawn_chance > 0 then
    local elite_chance = elite_spawn_chance / 100
    for _, UnitSpawnDefinition in pairs(spawner.result_units) do
      -- Reduce normal spawn weight
      for _, weight_entry in pairs(UnitSpawnDefinition[2]) do
        weight_entry[2] = weight_entry[2] * (1 - elite_chance)
      end
    end
    -- Add elite variants
    local elite_units = {}
    for _, size in pairs(biter_sizes) do
      local elite_name = size .. "-" .. enemy_type .. "-elite-" .. item_name
      local weight = {}
      for _, UnitSpawnDefinition in pairs(spawner.result_units) do
        if UnitSpawnDefinition[1]:find(size) then
          for _, w in pairs(UnitSpawnDefinition[2]) do
            table.insert(weight, {w[1], w[2] * elite_chance / (1 - elite_chance)})
          end
          break
        end
      end
      if #weight > 0 then
        table.insert(elite_units, {elite_name, weight})
      end
    end
    for _, elite_unit in pairs(elite_units) do
      table.insert(spawner.result_units, elite_unit)
    end
  end

  -- Use resource-based autoplace so spawners appear where resource patches would be
  spawner.autoplace = enemy_autoplace.enemy_spawner_autoplace(expr_name)

  if spawner.spawn_decoration and #spawner.spawn_decoration >= 4 then
    spawner.spawn_decoration[3].decorative = "enemy-decal-" .. item_name
    spawner.spawn_decoration[3].spawn_max_radius = 6
    spawner.spawn_decoration[4].decorative = "enemy-decal-transparent-" .. item_name
    spawner.spawn_decoration[4].spawn_min = 2
    spawner.spawn_decoration[4].spawn_max = 10
    spawner.spawn_decoration[4].spawn_max_radius = 12
  end

  data:extend{spawner}
end

-- =============================================================================
-- Main Resource Processing Function
-- =============================================================================

-- Track processed resources to avoid duplicates
local processed_resources = {}

local function get_resource_item(resource)
  if not resource or not resource.minable then return nil end
  if resource.minable.result then
    return resource.minable.result
  end
  if resource.minable.results and resource.minable.results[1] then
    local first = resource.minable.results[1]
    if first.type == "item" and first.name then
      return first.name
    elseif type(first[1]) == "string" then
      return first[1]
    end
  end
  return nil
end

function enemies_for_resource(resource_name)
  -- Skip if already processed
  if processed_resources[resource_name] then
    return
  end
  processed_resources[resource_name] = true

  local resource = util.copy(data.raw.resource[resource_name])
  if not resource then
    log("Biters for Resources: Resource '" .. resource_name .. "' not found, skipping")
    return
  end

  local item_name = get_resource_item(resource)
  if not item_name then
    log("Biters for Resources: Resource '" .. resource_name .. "' has no minable result, skipping")
    return
  end

  -- Verify the item exists
  if not data.raw.item[item_name] then
    log("Biters for Resources: Item '" .. item_name .. "' for resource '" .. resource_name .. "' not found, skipping")
    return
  end

  -- Create noise expression for this resource's spawning area
  local expr_name = create_resource_expression(resource_name, resource)

  graphics.enemy_decals(resource.map_color, item_name)
  for _, size in pairs(biter_sizes) do
    make_worm_copy(resource, item_name, size, resource_name, expr_name)
  end

  make_resource_units(resource.map_color, item_name, "biter", resource_name)
  make_spawner_copy(resource, item_name, "biter", resource_name, expr_name)
  make_resource_units(resource.map_color, item_name, "spitter", resource_name)
  make_spawner_copy(resource, item_name, "spitter", resource_name, expr_name)

  -- Mark for removal in data-final-fixes.lua (allows other mods to access autoplace first)
  -- data.raw.resource[resource_name].autoplace = nil
end

-- =============================================================================
-- Process Vanilla Resources
-- =============================================================================

for _, resource_name in ipairs(config.VANILLA_RESOURCES) do
  enemies_for_resource(resource_name)
end

-- =============================================================================
-- Crude Oil (Special Handling)
-- =============================================================================

do
  local resource_name = "crude-oil"
  local item_name = "variant-crude-oil-barrel"
  local resource = util.copy(data.raw.resource[resource_name])

  processed_resources[resource_name] = true

  local expr_name = create_resource_expression(resource_name, resource)

  graphics.enemy_decals(resource.map_color, item_name)
  for _, size in pairs(biter_sizes) do
    make_worm_copy(resource, item_name, size, resource_name, expr_name)
  end

  make_resource_units(resource.map_color, item_name, "biter", resource_name)
  make_spawner_copy(resource, item_name, "biter", resource_name, expr_name)
  make_resource_units(resource.map_color, item_name, "spitter", resource_name)
  make_spawner_copy(resource, item_name, "spitter", resource_name, expr_name)

  -- Mark for removal in data-final-fixes.lua
  -- data.raw.resource[resource_name].autoplace = nil
end

-- =============================================================================
-- Auto-Detect Modded Resources
-- =============================================================================

local nauvis_controls = data.raw.planet and data.raw.planet.nauvis
  and data.raw.planet.nauvis.map_gen_settings
  and data.raw.planet.nauvis.map_gen_settings.autoplace_controls

if auto_detect_resources then
  for name, resource in pairs(data.raw.resource) do
    local is_on_nauvis = (not nauvis_controls) or (nauvis_controls[name] ~= nil)
    local item_name = get_resource_item(resource)
    if item_name
       and resource.autoplace
       and not processed_resources[name]
       and is_on_nauvis
       and data.raw.item[item_name]
    then
      log("Biters for Resources: Auto-detected modded resource '" .. name .. "'")
      enemies_for_resource(name)
    end
  end
end


-- =============================================================================
-- Disable Vanilla Enemy Spawning
-- =============================================================================

for _, size in pairs(biter_sizes) do
  if data.raw.unit[size .. "-spitter"] then
    data.raw.unit[size .. "-spitter"].autoplace = nil
  end
  if data.raw.unit[size .. "-biter"] then
    data.raw.unit[size .. "-biter"].autoplace = nil
  end
  if data.raw.turret[size .. "-worm-turret"] then
    data.raw.turret[size .. "-worm-turret"].autoplace = nil
  end
end
if data.raw["unit-spawner"]["spitter-spawner"] then
  data.raw["unit-spawner"]["spitter-spawner"].autoplace = nil
end
if data.raw["unit-spawner"]["biter-spawner"] then
  data.raw["unit-spawner"]["biter-spawner"].autoplace = nil
end
