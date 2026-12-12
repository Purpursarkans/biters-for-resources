local util = require("__core__/lualib/util")
local multiplier = 10

local barrel = util.copy(data.raw.item["crude-oil-barrel"])
barrel.name = "variant-crude-oil-barrel"
barrel.localised_name = {"item-name.variant-filled-barrel", barrel.localised_name}
barrel.icons[1].tint = util.copy(barrel.icons[2].tint)
barrel.icons[2].tint = barrel.icons[3].tint
barrel.stack_size = barrel.stack_size * multiplier
data:extend{barrel}

data:extend{
  {
    type = "recipe",
    name = "empty-variant-crude-oil-barrel",
    localised_name = {"recipe-name.empty-variant-filled-barrel", barrel.localised_name},
    categories = {"crafting-with-fluid"},
    energy_required = 0.2,
    subgroup = "empty-barrel",
    order = "c[empty-variant-crude-oil-barrel]",
    icons = util.copy(data.raw.recipe["empty-crude-oil-barrel"].icons),
    icon_size = 64, icon_mipmaps = 4,
    enabled = false,
    ingredients =
    {
      {type = "item", name = "variant-crude-oil-barrel", amount = multiplier}
    },
    results=
    {
      {type = "fluid", name = "crude-oil", amount = 50},
    },
    allow_decomposition = false,
    always_show_products = true,
    show_amount_in_title = false
  } --[[@as data.RecipePrototype]]
}
data.raw.recipe["empty-variant-crude-oil-barrel"].icons[1].tint = util.copy(data.raw.recipe["empty-variant-crude-oil-barrel"].icons[2].tint)
data.raw.recipe["empty-variant-crude-oil-barrel"].icons[2].tint = data.raw.recipe["empty-variant-crude-oil-barrel"].icons[3].tint

table.insert(data.raw["technology"]["fluid-handling"].effects, {type = "unlock-recipe", recipe = "empty-variant-crude-oil-barrel"})

-- =============================================================================
-- Auto-Detect Modded Resources (run in data-updates so all mods have loaded)
-- =============================================================================

local auto_detect_resources = settings.startup["biters-for-resources-auto-detect-resources"].value
local nauvis_controls = data.raw.planet and data.raw.planet.nauvis
  and data.raw.planet.nauvis.map_gen_settings
  and data.raw.planet.nauvis.map_gen_settings.autoplace_controls

local function get_resource_item(resource)
  if not resource or not resource.minable then return nil end
  if resource.minable.result then return resource.minable.result end
  if resource.minable.results and resource.minable.results[1] then
    local first = resource.minable.results[1]
    if first.type == "item" and first.name then return first.name end
    if type(first[1]) == "string" then return first[1] end
  end
  return nil
end


local config = require("__biters-for-resources-rebalanced-and-extended-fork__/config")

local skip_resources = {
  ["crude-oil"] = true
}
for _, res_name in ipairs(config.VANILLA_RESOURCES) do
  skip_resources[res_name] = true
end

if auto_detect_resources and enemies_for_resource then
  for name, resource in pairs(data.raw.resource) do
    local is_on_nauvis = (not nauvis_controls) or (nauvis_controls[name] ~= nil)
    local item_name = get_resource_item(resource)
    if item_name
       and resource.autoplace
       and not skip_resources[name]
       and is_on_nauvis
       and data.raw.item[item_name]
    then
      log("Biters for Resources: Auto-detected modded resource '" .. name .. "'")
      enemies_for_resource(name)
    end
  end
end
