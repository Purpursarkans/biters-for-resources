-- Graphics generation for Biters for Resources mod
-- Refactored to use loop-based generation instead of hardcoded arrays

local config = require("__biters-for-resources-rebalanced-and-extended-fork__/config")

local graphics = {}

-- Generate a single picture entry from config data
local function generate_picture(base_path, index, pic_data, priority)
  local filename_suffix = string.format("%02d.png", index)
  local pic = {
    filename = base_path .. filename_suffix,
    width = pic_data.width,
    height = pic_data.height,
    shift = util.by_pixel(pic_data.shift[1], pic_data.shift[2]),
    hr_version = {
      filename = base_path:gsub("([^/]+)%.png$", "hr-%1"):gsub("/$", "/hr-") .. filename_suffix,
      width = pic_data.hr_width,
      height = pic_data.hr_height,
      shift = util.by_pixel(pic_data.hr_shift[1], pic_data.hr_shift[2]),
      scale = 0.5
    }
  }
  if priority then
    pic.priority = priority
    pic.hr_version.priority = priority
  end
  return pic
end

-- Generate pictures array from config data
local function generate_pictures(base_path, pic_data_array, priority)
  local pictures = {}
  for i, pic_data in ipairs(pic_data_array) do
    pictures[i] = generate_picture(base_path, i - 1, pic_data, priority)
  end
  return pictures
end

-- Apply tint to all pictures in an array
local function apply_tint_to_pictures(pictures, tint)
  for _, pic in pairs(pictures) do
    pic.tint = tint
    if pic.hr_version then
      pic.hr_version.tint = tint
    end
  end
end

-- Main function to create enemy decals for a resource
graphics.enemy_decals = function(map_color, item_name)
  -- Create enemy-decal variant
  local enemy_decal = util.copy(data.raw["optimized-decorative"]["enemy-decal"])
  enemy_decal.name = enemy_decal.name .. "-" .. item_name
  enemy_decal.pictures = generate_pictures(
    "__biters-for-resources-rebalanced-and-extended-fork__/graphics/enemy-decal/enemy-decal-",
    config.ENEMY_DECAL_PICTURES
  )

  -- Create enemy-decal-transparent variant
  local enemy_decal_t = util.copy(data.raw["optimized-decorative"]["enemy-decal-transparent"])
  enemy_decal_t.name = enemy_decal_t.name .. "-" .. item_name
  enemy_decal_t.pictures = generate_pictures(
    "__biters-for-resources-rebalanced-and-extended-fork__/graphics/enemy-decal/enemy-decal-t-",
    config.ENEMY_DECAL_T_PICTURES
  )

  -- Create shroom-decal variant
  local shroom_decal = util.copy(data.raw["optimized-decorative"]["shroom-decal"])
  shroom_decal.name = shroom_decal.name .. "-" .. item_name
  shroom_decal.pictures = generate_pictures(
    "__biters-for-resources-rebalanced-and-extended-fork__/graphics/shroom-decal/shroom-decal-",
    config.SHROOM_DECAL_PICTURES,
    "extra-high"
  )

  -- Determine tint color (coal is special - use dark gray)
  local tint = util.copy(map_color)
  if item_name == "coal" then
    tint = {0.2, 0.2, 0.2}
  end

  -- Apply tint to all decals
  apply_tint_to_pictures(enemy_decal.pictures, tint)
  apply_tint_to_pictures(enemy_decal_t.pictures, tint)
  apply_tint_to_pictures(shroom_decal.pictures, tint)

  data:extend{enemy_decal, enemy_decal_t, shroom_decal}
end

return graphics
