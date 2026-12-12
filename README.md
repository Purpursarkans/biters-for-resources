# Biters for resources

All resources are replaced by enemies that drop those resources when killed.

The base game biters are disabled, the "Enemy bases" slider in the map generation screen does nothing. Enemy expansion is disabled.
The evolution settings still have an effect, as does the peaceful mode setting.

The amount of biter nests spawned per resource can be adjusted with the usual resource sliders in the map generation screen.

Developed for an otherwise vanilla game. Aims to be balanced for large multiplayer games with a focus on farming biters/spitters for resources without killing spawners.

Loot dropped by enemies (default settings, scaling = 1):

| Enemy Type | Base Drop | With Elite (5x) |
|------------|-----------|-----------------|
| Biters & Spitters | 2-5 items | 10-25 items |
| Worms (15x multiplier) | 30-75 items | 150-375 items |
| Spawners (50x multiplier) | 50-150 items | N/A |

All values are configurable via mod settings. Loot can be further increased by:
- Size scaling multipliers (small/medium/big/behemoth)
- Per-resource multipliers
- Evolution bonus (runtime)
- Distance from spawn bonus (runtime, optional)

Crude oil is dropped as barrels that can be emptied with the ratio 10 barrels -> 50 crude oil. Emptying these barrels does *not* result in empty barrels.
Obtaining uranium ore does not require sulfuric acid, it is simply dropped by the enemies.

## Forked from [phiresky's Biters for Resources](https://mods.factorio.com/mod/biters-for-resources-rebalanced-and-extended) ([originally by Bilka](https://mods.factorio.com/mod/biters-for-resources))

The following changes were added in this fork:

### Factorio 2.1 Port & Improvements

- **Updated for Factorio 2.1 API:** Migrated loot prototypes to the unified `ItemProductPrototype` format (`type = "item"`, `name`, `independent_probability`, `amount_min`/`amount_max`) and updated fluid barrel recipes to use `categories` arrays.
- **Fixed Elite Enemy Visuals:** Reworked layer tinting in `data.lua` to preserve shadows and base body layers while applying a distinct golden shell highlight across all enemy tiers.
- **Space Age & Planetary Mod Protection:** Restricted resource auto-detection strictly to Nauvis (`nauvis.map_gen_settings.autoplace_controls`), preventing the mod from wiping out scrap on Fulgora or custom ores on modded planets (such as Maraxsis).
- **Enhanced Modded Ore Auto-Detection:**
  - Moved auto-detection to `data-updates.lua` so late-loading mods are properly detected.
  - Added support for modern `minable.results` tables alongside legacy `minable.result`.
  - Dynamically resolves item icons and sizes from prototypes instead of hardcoded `__base__` paths.
- **Searchable Map Tags for Spawners:** Automatically places map chart tags with resource icons on discovered and newly built resource spawners (making them searchable via `Ctrl+F` on the map) and removes tags once a cluster is cleared.
