# Changelog

## 2026.3-1.0.21.874-beta

### New Content

- Block elements that use a custom Blockbench-style JSON model (`renderType` 2)
  are now rendered in Forge 1.7.10 through a generated client-side
  `ISimpleBlockRenderingHandler`. The model geometry is loaded from the
  generated `models/custom` resources (elements, per-face UVs, texture
  references, rotation and texture size are supported), and each block's
  exported texture map is registered under its unlocalized name.
- Armor elements can use converted Java helmet models and custom helmet
  textures. The generated helmet item exposes its `ModelBiped` subclass
  through `getArmorModel` and returns the configured entity texture from
  `getArmorTexture`; the other armor slots keep the standard armor layer
  textures.

### Changes

- Full-cube blocks with per-face textures now override `getIcon` to render
  separate top, bottom, front, back, left and right icons instead of one
  texture applied to all six faces.
- Key binding triggers listen to raw keyboard events and no longer create
  1.7.10 `KeyBinding` objects. This avoids Minecraft 1.7.10's single-entry
  key map replacing a vanilla control that shares the same key code.

### Fixes

- Fixed a custom key trigger assigned to W blocking vanilla forward movement
  (and the same conflict for any other shared key code).
- Fixed converted full-cube blocks losing their per-face textures and
  converted custom-model blocks rendering as a single textured cube or an
  invisible model.
- Fixed custom helmet pieces always using the default melon armor model and
  layer texture regardless of their configured helmet model and texture.

## 2026.3-1.0.20.860-beta

### Fixes

- Added 1.7.10 direction mappings for the core Direction Constant procedure
  block, which now emits `ForgeDirection.EAST`, `WEST`, `SOUTH`, `NORTH`, `UP`
  and `DOWN` instead of unresolved bare constant names in generated
  procedures.
- Mapped 1.7.10 blocks that have no item form (air, lit redstone lamp and ore,
  melon and pumpkin stems, piston extension/head, powered and unpowered
  comparators/repeaters, redstone wire, standing and wall signs, tripwire and
  unlit redstone torch) so block inputs in procedures resolve to their real
  blocks instead of falling back to the default apple item.
- Converted workspaces that reference the modern `Blocks.MAGMA` constant no
  longer emit a non-existent 1.7.10 field or the default apple item; the
  block is approximated with 1.7.10 netherrack, since magma blocks were added
  in Minecraft 1.10.

## 2026.3-1.0.19.858-beta

### New Content

- Added Forge 1.7.10 `OreDictionary`-backed support for workspace tag elements.
  `ITEMS` and `BLOCKS` tags are flattened (including nested tag references),
  registered during pre-initialization by a generated
  `<JavaModName>OreDictionary` helper, and exposed to recipes and procedures
  through a shared `getOres(String)` lookup. Common vanilla and Forge tag names
  map to conventional 1.7.10 ore-dictionary names.

### Changes

- Crafting recipes using `TAG:` ingredients now register Forge
  `ShapedOreRecipe` or `ShapelessOreRecipe` instances, and smelting, blasting,
  smoking, campfire cooking, stone cutting and smithing templates expand tag
  inputs through the generated ore dictionary so any matching item can be
  used.
- `block_random_from_tag`, `item_random_from_tag` and the block/item ore
  dictionary comparison helpers now query the generated tag registry at
  runtime, while `block_is_tagged_in` recognises direct entries and nested tag
  references.

## 2026.3-1.0.18.850-beta

### New Content

- Added 15 procedure blocks, raising the 1.7.10 coverage to 478 of the 506
  core procedure blocks: `block_is_tagged_in` resolves workspace `BLOCKS` tag
  entries at generation time; the twelve `blockstate_*` and `block_set_*`
  boolean, integer, enum and direction helpers read and update block metadata
  through the generated `MCBlockState` holder; `entity_iteminoffhand` returns
  an empty stack; `item_show_totemlike_animation` is a side-effect-free no-op.
- Added command argument templates (`cmdargs/`) for item, block state, literal
  and called-procedure arguments so modern command elements can be converted
  to 1.7.10 commands.

### Changes

- Tag elements carried over from modern generators are ignored safely instead
  of stopping the build: 1.7.10 has no data-pack registry, and a disabled tag
  specification keeps generation in sync with tag-bearing workspaces.
- Updated generated legacy compatibility for converted workspaces: modern
  block sound types fall back to the closest 1.7.10 `soundType` values, custom
  creative tabs are resolved by element name and their icons are created
  lazily, vendored `minecraft:heart_of_the_sea` item icons fall back to
  `minecraft:ender_eye`, and common particle sprites are bound from the
  element's own `textures/particle` image.

### Fixes

- Fixed workspaces containing tag, command or particle elements failing code
  generation or compilation with 1.7.10: corrected block/item/block-state
  comparison helpers, empty item stack casts, look-angle and ray-tracing
  helpers, rain/underwater checks, imports for potion, enchantment and
  direction names, projectile renderer and villager trade imports.
- Fixed converted mods crashing on startup when they declare more potion
  effects and potion items than the 32 vanilla slots can hold; generated
  helpers now grow `Potion.potionTypes` on Java 8 up to the 128-entry limit.
- Fixed a first-frame crash when creative tab icons were read before blocks
  were registered, custom tabs showing empty because of a registry/element
  name mismatch, and client initializers for key bindings, overlays and
  particles being inaccessible.
- Fixed custom particles looking up their sprite under the block atlas path;
  they now draw with their own `textures/particle/<registry>.png` texture.

## 2026.3-1.0.17.803-beta

### Fixes

- Fixed a crash while loading a world when the workspace contains scheduled
  server work. The generated tick and world listener classes are now public,
  so Forge's event bus can invoke their handlers instead of failing with an
  access error for the generated server-work initializer.

## 2026.3-1.0.16.802-beta

### New Content

- Added five procedure blocks that close the remaining gaps which can be
  represented on 1.7.10: `world_data_biomeat_tag` checks the biome at a
  position against common biome tag names through Forge's `BiomeDictionary`
  (including the overworld, Nether and End tags); `world_data_israided`,
  `block_is_waterloggable`, `entity_is_glowing` and
  `entity_is_elytra_flying` are available as constant-false predicates because
  those concepts do not exist in 1.7.10.
- Added the `player_critical_hit` event trigger, implemented with Forge's
  `AttackEntityEvent` and the vanilla 1.7.10 critical-hit condition. It exposes
  the damage modifier (1.5 for a critical hit, otherwise 1.0) and the
  `isvanillacritical` flag.

### Changes

- Procedure coverage is now 463 of 506 core blocks and trigger coverage is 52
  of 65 core triggers. The remaining 43 procedure blocks and 13 triggers stay
  unavailable because they depend on APIs that Forge 1.7.10 does not provide,
  including numeric game rules.

## 2026.3-1.0.14.794-beta

### New Content

- Procedure and trigger coverage is now complete for everything Forge 1.7.10
  can support: 458 procedure blocks and 51 event triggers, including world,
  block, inventory, entity, item, NBT, command, loot, parameter and return
  helpers.
- Added ten procedure variable types with their generated helper classes and
  mappings, plus mod element definitions for commands, GUIs, overlays, key
  bindings, achievements, potions, particles, projectiles, living entities,
  special entities, loot tables, structures, features, biomes, dimensions,
  villager professions and trades, attributes, game rules, custom code and
  item extensions.
- Generated GUI containers, inventory handling, entity renderers, AI tasks,
  biome and dimension registration, and world generation features are now
  wired into the mod base and element initializers.
- Mixin support is embedded in the generated workspace build: a non-obfuscated
  Mixin jar is emitted with the mod, with the companion Mixin configuration
  and the Nether biome tweak used by generated dimensions.

### Changes

- The mod base now uses a single unconditional mod instance, initializes GUIs
  only when GUI elements exist, and registers every generated element family
  from one guarded initialization sequence.
- Global variable support is now initialized only when the workspace actually
  defines global variables, so workspaces without variables generate without
  template warnings.
- Documentation and element notes in the plugin repository describe the new
  element families, procedure and trigger coverage, code generation details,
  and the remaining unsupported blocks and triggers for this legacy platform.

### Fixes

- Procedure and trigger templates generated during a full workspace
  regeneration now use the configured block mappings, explicit imports and
  helper initializers, so the regenerated test workspace compiles cleanly.
- Biome and dimension templates no longer rely on features that are absent
  from the Forge 1.7.10 runtime; portal teleportation, chunk providers and
  portal triggers use the legacy APIs.

## 2026.3-1.0.13.400-beta

### Fixes

- Procedure classes generated for Forge 1.7.10 now declare every Minecraft
  and Forge type they use through explicit imports, so procedures that
  reference blocks, worlds, players, chat messages or explosions compile
  again in workspaces.
- Block inputs in procedure blocks now resolve through the configured block
  mapping both for plain generated expressions and for editor item values.
  Vanilla blocks such as oak stairs, glowstone and red mushroom block are no
  longer replaced by the default item when their code is generated.

## 2026.3-1.0.12.397-beta

### New Content

- Procedure mod elements can now be created, edited, saved and generated for
  Forge 1.7.10 workspaces.
- Added 208 procedure blocks covering control flow, world and block helpers,
  entity helpers, item helpers, math and vector operations.
- Added 42 event triggers, registered through the Forge 1.7.10 event bus, and
  generated procedure entry points called during mod pre-initialization.
- Added type, entity, enchantment, particle and game mode mappings used by
  procedure code generation, together with local and global variable helpers.
## 2026.3-1.0.11.115-beta

### Changes

- Development client runs now use a bounded G1 garbage-collected heap and
  lighter default display options, so the test client stays responsive with
  much lower memory use.
- Fishing rods now keep their line out after casting until they are used again,
  and both the idle and cast poses use the configured rod texture.
- Empty fluid buckets now fall back to the vanilla empty bucket texture when no
  custom bucket texture is configured.
- New workspaces start with lighter display defaults in `run/options.txt`
  (render distance 5, fast graphics, mipmap level 2, vertical sync off). The
  defaults can be edited or removed from the workspace.

### Fixes

Fixed 4 bug(s).
- The development client became progressively slow and memory hungry, to the
  point of making the whole desktop stutter.
- Fishing rods displayed a missing-item texture.
- A cast fishing line snapped back immediately instead of staying out.
- Empty fluid buckets displayed a missing-item texture.

## 2026.3-1.0.10.108-beta

### Fixes

Fixed 6 bug(s).
- Normal plants with the default drop generated an invalid item reference in
  their drop code, so a workspace containing such a plant failed to compile.
  The generated drop code now compiles and the plant drops itself in game.
- Double plants rendered their top texture on both halves and ignored the
  bottom texture. The lower half now uses the configured bottom texture and
  falls back to the top texture only when the bottom texture is empty.
- Normal plant elements could not be opened in the editor after a workspace
  build failure because their potion effect data was missing. Potion effect
  mappings are now supplied and normal plants keep the effect and duration
  fields, so the editor opens them again.
- Generated fluids created their fluid stack before the fluid was registered,
  so the game crashed during mod initialization. Fluid blocks and buckets now
  register the fluid before they are instantiated.
- Enchantments restricted to swords could also be applied to axes. Sword-only
  enchantments now apply only to swords.
- Shields could not be used to block because the generated item had no item use
  action. Shields now raise on right click and block damage through the Forge
  1.7.10 item use action.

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
