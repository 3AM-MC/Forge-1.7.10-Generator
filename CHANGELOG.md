# Changelog

## 2026.3-1.0.9.100-beta

### New Content

- Added tool elements. Pickaxes, axes, shovels, hoes, swords, shears and
  fishing rods are generated as native Forge 1.7.10 items with their harvest
  level, durability, efficiency, damage, enchantability, repair items, block
  drops tier, rarity and creative tabs.
- Added armor set elements. Every enabled helmet, chestplate, leggings and
  boots piece is generated and registered as its own armor item with damage
  reduction, durability multiplier, enchantability, repair items, rarity and
  an armor layer texture path.
- Added plant elements. Normal, sapling, growable and double plants are
  generated as cross-shaped blocks with a placement ground rule, optional
  custom drops, experience, replaceability and flammability. Saplings grow
  into vanilla oak trees and double plants are emitted as single blocks.
- Added fluid elements. Each fluid comes with a flowing block, an optional
  bucket and a bucket fill handler, and supports density, viscosity,
  temperature, luminosity and flow rate settings.
- Added brewing and recipe generation. Shaped and shapeless crafting,
  smelting, blasting, smoking, campfire cooking, stone cutting and smithing
  inputs produce registrations in the 1.7.10 recipe system; blasting, smoking
  and campfire cooking become furnace recipes, while stone cutting and
  smithing become shapeless crafting recipes. Brewing recipes are skipped
  because Forge 1.7.10 has no data-driven brewing registry.
- Added enchantment elements with level range, weight, treasure and
  villager-trade flags, supported items or slots and incompatibility lists.
- Added potion effect elements with liquid colour, harmful flag, instant
  flag, maximum level and an optional inventory effect icon.
- Expanded the block and item mappings to the full Minecraft 1.7.10 block and
  item sets with metadata variants, so elements and recipe ingredients can
  reference them.
- Custom elements referenced by creative tab icons, enchantment item lists
  and recipe ingredients now resolve to their own registration holder for
  blocks, plants, tools, armor pieces and fluid buckets.

### Fixes

Fixed 1 bug(s).
- Blocks using the slime step sound generated a reference to a field that
  does not exist on Forge 1.7.10; they now fall back to the stone step sound.

## 2026.3-1.0.8.28-beta

### New Content

- Generated workspaces now select their repositories from a network profile
  (`auto`, `official`, `cn`, `ru`), resolved once from the Gradle property
  `networkProfile` or the `MCREATOR_NETWORK_PROFILE` environment variable. The
  Mainland China profile routes Forge and Mojang artifacts through the BMCLAPI
  mirror and keeps the replaced hosts as trailing fallbacks, so an artifact the
  mirror does not carry is still found.

### Changes

- Moved the build chain to Gradle 9.9.3 for the plugin wrapper and for the
  generated-workspace wrapper.
- The workspace base declares `subversion: 1` so existing generated workspaces
  refresh their wrapper settings and receive the network profile scripts.

## 2026.3-1.0.6.19-beta

### Fixes

Fixed 1 bug(s).
- Generated blocks referenced the non-existent `Block.GROUND` field because
  MCreator's upper-case step-sound values were written unchanged.

## 2026.3-1.0.5.18-beta

### Fixes

Fixed 1 bug(s).
- Creative tab icons allocated an `ItemStack` on every `getTabIconItem` call
  instead of reusing a cached instance.

## 2026.3-1.0.4.17-beta

### New Content

- Creative tabs with custom icons and optional search bars.
- Food item fields: nutrition, saturation, meat and always edible.
- A plain full-cube block with material, texture, hardness, resistance, step
  sound, creative tabs, harvest tool and level, light opacity and unbreakable
  options.
- The `tile.<modid>.<registryname>.name` localization key and the `en_US.lang`
  resource name required by 1.7.10.

### Fixes

Fixed 1 bug(s).
- Localized items generated `assets/<modid>/lang/en_us.lang`, which 1.7.10 does
  not load.

## 2026.3-1.0.2.15-beta

### Changes

- The generated 1.7.10 workspace uses RetroFuturaGradle 2.0.6 on Gradle 9.9.2
  instead of ForgeGradle 1.2 on Gradle 4.4.1.
- The workspace runs Gradle on MCreator's modern JDK while compiling the mod
  with a Java 8 toolchain, detected locally or provisioned by Foojay.

## 2026.3-1.0.1.13-beta

### New Content

- Forge 1.7.10 generator skeleton with a basic item element.
- Template render smoke test for the mod class, item registry, item class and
  `mcmod.info`.

### Fixes

Fixed 1 bug(s).
- The render smoke test searched the generator root instead of the templates
  directory and therefore found no templates.
