# Changelog

## 2026.3-1.0.35.970-beta
### Fixes
- Exported mod jars using the Mixin tweaker now also declare that their core plugin contains an FML mod, so Forge 1.7.10 loads the jar once instead of examining it twice.
- Block-state helpers resolve the declared property names used by state maps and procedures, including namespaced custom properties and numbered properties.
- Custom multi-state block models render the correct item variant from its metadata, including when the inventory icon does not use the block registry name.

## 2026.3-1.0.34.967-beta
### Changes
- Block redstone behavior now relies on explicit on/off procedures and declared block state properties; implicit automation and power-state guessing from property names have been removed.
- World-generation features use only declared host blocks; guessing host rocks from tag text has been removed.
- Selected item textures are kept exactly as chosen. When the target Minecraft version lacks a sprite, the normal missing-texture indicator is shown instead of substituting a different item texture.
- Block-state helpers only access declared properties; implicit name and alias inference has been removed from block states and custom item model rendering.

### Fixes
Fixed 56 bug(s).
- Armor using plant repair materials failed to compile.
- Armor repair materials did not accept custom armor pieces or fluid buckets.
- Items assigned to several creative tabs appeared only in the first selected tab.
- Tools using plant repair materials failed to compile.
- Tool repair materials did not accept custom armor pieces or fluid buckets.
- Lure on custom fishing rods had no effect.
- Double plants could drop an item with different metadata from the plant registered in creative tabs.
- Bone meal used on the lower half of a double plant ignored configured drops and drop amounts.
- Fluid buckets assigned to several creative tabs appeared only in the first selected tab.
- Dispenser behavior extensions targeting vanilla items or blocks failed to compile.
- Middle-click pick-block on double plants returned an item that did not match the creative tab entry.
- Blocks combining slabs with redstone callbacks failed to compile.
- Blocks combining slabs with rotation placement failed to compile.
- Redstone procedures on blocks without a powered state could fire repeatedly while powered or never fire when power turned off.
- Biomes configured to spawn ocelots failed to compile.
- Birch tree generation could use the wrong leaf type and tree generator.
- Standard icon_* item textures were looked up in the wrong folder, leaving custom model faces blank.
- Legacy pixel-coordinate model UVs were misaligned on affected faces.
- GUI checkboxes could display an initial state that differed from the server state.
- Sliders with a configured step stored unquantized values.
- GUI backgrounds could be rendered twice.
- GUI network handlers accepted unchecked container, position and range values from clients.
- Mobs with fractional armor bonus values failed to compile.
- Mob hurt procedures were called without the damage amount.
- Mob hurt procedures could not cancel damage through their logic return value.
- Mob kill procedures were called without the damage source.
- Mob fall procedures were called without the damage source.
- Mob right-click procedures were called without the held item.
- Mob right-click procedures ignored their configured action result.
- Mob spawn-condition procedures referenced unavailable position and world values.
- Creature spawn light checks depended on daylight and rejected valid spawns.
- Projectile block-hit procedures were called without the immediate source entity.
- Projectile custom damage, knockback and sticking state were lost after reload.
- Triangular and biased feature height distributions were generated as uniform distributions instead of preserving their configured shape.
- Mobs equipped with or dropping vanilla items failed to compile.
- Default direction conversion for doors and trapdoors read the wrong facing and corrupted state bits when writing direction.
- Block-state integer properties accepted values above their declared maximum.
- Armor models imported from Blockbench with a mirror call between texOffs and addBox could be empty.
- Achievements using a block icon failed to compile.
- Entity attribute restrictions failed to compile for vanilla and custom entity types.
- Custom particles could appear unlit or incorrectly bright.
- Custom boats that crashed or fell apart dropped vanilla planks and sticks instead of the custom boat item.
- Custom potion items filled creative tabs with unrelated vanilla potion variants.
- Incompatibility lists for enchantments ignored vanilla entries, allowing conflicting enchantments together.
- Non-player entities entering custom portals bypassed the custom teleporter.
- Dimension spawn searches ignored allowed biomes and could return disallowed candidates.
- Dimensions configured to allow respawning still rejected respawn location checks.
- End-style dimensions used an approximate fog color instead of the 1.7.10 value.
- Custom dimension travel could place entities on the Nether roof, inside terrain or above the void.
- Nested vanilla and Forge ore dictionary tags were silently discarded.
- Ore dictionary lookups missed common 1.7.10 tag aliases for planks, logs, saplings, leaves, slabs, ores, ingots, gems and dusts.
- Tasks scheduled in the END server phase expired one tick late.
- Furnace fuels configured with vanilla items or blocks failed to compile.
- Double slabs in generated structures were placed as single slabs.
- Structures placed with flags 2 left stale block states because neighbors were not notified.
- Additional procedure code for template extensions was generated inside the execute method, so helper members failed to compile.

## 2026.3-1.0.31.929-beta
### Fixes
Fixed 2 bug(s).
- Full blocks that use the slab render type could be regenerated as slabs with duplicate neighbor updates, causing slab rendering and compile errors.
- Item tag checks used by right-click procedures could reject mapped block items and metadata variants such as torches and tall grass.

## 2026.3-1.0.30.927-beta
### Fixes
Fixed 4 bug(s).
- Half slabs could render as full cubes or lose their inventory icons.
- Opaque custom-rendered blocks could appear black outdoors because their sampled light brightness was zero.
- Inventory routines could fail to detect empty slots when comparing a stack with air, preventing automatic crafting outputs and similar item transfers.
- Farmland walk-on procedures failed to compile because the block state variable was not declared.

## 2026.3-1.0.29.924-beta
### Fixes
Fixed 3 bug(s).
- Blocks with walk-on procedures could fail regeneration or fail to compile.
- Blocks with destroyed-by-player procedures failed to compile because the callback did not exist in Forge 1.7.10 and could not call void procedures.
- Custom item models could fail to compile because the generated renderer accessed a private tessellator field.

## 2026.3-1.0.28.922-beta
### Fixes
Fixed 6 bug(s).
- Converted full-cube blocks could render as slabs because their render type was interpreted as a slab.
- Crop blocks could render and appear in inventories as full cubes.
- Blocks with placement conditions, destruction procedures or walk-on procedures did not invoke those procedures.
- State-dependent lantern blocks could lose their facing property and fail to select the placed floor, ceiling or wall model.
- Rotated block models and blocks using front/side or pillar textures did not follow their facing or axis.
- Block tag checks and block equality checks could reject blocks whose metadata was non-zero, preventing tagged crop and machine interactions.

## 2026.3-1.0.27.917-beta
### Fixes
Fixed 2 bug(s).
- Generated block classes could fail to compile because ForgeDirection or block-procedure support types were not imported for rotation, lighting, activation and redstone callbacks.
- Generated tile entity classes could fail to compile because extra NBT keys were read as plain objects instead of strings.

## 2026.3-1.0.26.915-beta
### New Content
- Generated tile entities now keep procedure-managed custom NBT data alongside their inventories.
### Changes
- Block procedures now run for scheduled ticks, block placement and redstone changes according to their element triggers.
### Fixes
Fixed 5 bug(s).
- GUI sliders could jump back while dragging because their client-side state was not updated.
- Procedures that read an item registry name from an empty or invalid stack could throw an exception.
- Machines could lose their saved working state and inventory data after reloading a world.
- Blocks with a custom rotation mode could expose incorrect facing or axis property values to procedures.
- Redstone and scheduled-tick procedures attached to generated blocks could fail to execute.

## 2026.3-1.0.25.910-beta
### Fixes
Fixed 3 bug(s).
- Item extension procedures for dispensers could fail to compile because the generated direction value used an incompatible type.
- Procedures that replace a block could generate invalid code when the selected block had no Forge 1.7.10 block mapping.
- Biome ground and filler block fields could generate an item expression instead of a block expression for unmapped blocks.

## 2026.3-1.0.24.907-beta
### New Content
- Doors and trapdoors from converted workspaces now place and render as two-block doors and native trapdoors instead of full-block cubes.
### Changes
- Generated developers workspaces move incompatible save folders into a quarantine folder before starting the Forge 1.7.10 client.
### Fixes
Fixed 6 bug(s).
- Converted Forge 1.7.10 workspaces could fail to start because modern save worlds were present.
- Door items did not place complete doors and trapdoors rendered as full blocks.
- Procedures that changed boolean, enum or integer block properties could update the wrong property bits or ignore the property name.
- Procedure-driven light level changes on blocks with mixed properties could fail to refresh their emitted light.
- Procedures using extension templates could be generated with an invalid class brace layout.
- Custom GUI screen textures could be generated outside the workspace resource folders.

## 2026.3-1.0.24.898-beta
### Fixes
Fixed 4 bug(s).
- Blocks whose light level is returned by a procedure kept their previous emitted light after block state changes.
- Converted workspaces could fail to compile when procedures read configuration values or queried the held item of a non-player entity.
- Converted workspaces could fail to compile when GUI slots used procedures for pickup or placement rules.
- Entity tag and entity-blocking procedures could fail to compile or produce unresolved references in converted workspaces.

## 2026.3-1.0.23.886-beta
### New Content
- Blockstate-dependent custom JSON models, textures, face rotations and cross render types render on Forge 1.7.10 through metadata-backed blockstate properties.
- JSON models serve as inventory and held icons for custom-model blocks and items through a generated item renderer.
- `onRightClickedOnBlock` procedures run for generated items and tools, and custom armor pieces use their configured Java helmet model and entity texture.
- Redstone-powered custom blocks react to placement, block updates and neighbor changes with generated light-level overrides. Redstone-lamp style blocks follow signal level, while copper-bulb style blocks toggle lit state on a rising signal.
### Changes
- Block and item tag checks in procedures use the runtime OreDictionary-backed tag registry, including nested tag references.
- Custom model UVs use Minecraft's 0..16 convention, and vertically stacked animation sheets sample the active frame.
- Converted item display names resolve the generated localization key directly.
### Fixes
Fixed 11 bug(s).
- Converted cut-melon items did not place their blocks when used on a block.
- JSON-model blocks and items used flat sprites for inventory and held icons instead of their models.
- Converted item names displayed a trailing `.name` suffix.
- Some JSON model textures appeared enlarged or misplaced.
- Animated JSON model textures drawn from stacked frame sheets showed incorrect frames.
- Blocks with blockstate-dependent models or textures displayed the default model for every state.
- Redstone-powered carved melon lamps did not change model, texture or emitted light with redstone signals.
- Copper-bulb-style carved melon lamps did not toggle their lit state on a rising redstone signal.
- Converted Luck and Unluck effects referred to an unavailable potion and could crash when applied.
- Procedures that set entity saturation could fail at runtime.
- Some converted gem-spawning procedures crashed when their computed drop was empty.

## 2026.3-1.0.22.874-beta
### New Content
- Custom Blockbench-style JSON models (`renderType` 2) render on Forge 1.7.10 through a generated client-side block renderer. Model geometry loads from generated `models/custom` resources with elements, per-face UVs, texture references, rotation and texture size, and each block's exported texture map is registered under its unlocalized name.
- Armor elements can use converted Java helmet models and custom helmet textures. A generated helmet item exposes its `ModelBiped` subclass through `getArmorModel` and returns the configured entity texture from `getArmorTexture`; the other armor slots keep standard armor layers.
### Changes
- Full-cube blocks with per-face textures override `getIcon` to render separate top, bottom, front, back, left and right icons instead of one texture on all faces.
- Key binding triggers listen to raw keyboard events without creating 1.7.10 `KeyBinding` objects, avoiding the single-entry key map replacing a vanilla control with the same key code.
### Fixes
Fixed 3 bug(s).
- A custom key trigger assigned to W blocked vanilla forward movement, and other shared key codes conflicted with vanilla controls.
- Converted full-cube blocks lost their per-face textures, and converted custom-model blocks rendered as a single textured cube or an invisible model.
- Custom helmet pieces always used the default melon armor model and layer texture regardless of their configured helmet model and texture.

## 2026.3-1.0.20.860-beta
### Fixes
Fixed 3 bug(s).
- The Direction Constant procedure block emitted unresolved bare direction names instead of Forge 1.7.10 direction constants.
- Procedure block inputs for blocks without an item form (air, lit redstone lamp and ore, melon and pumpkin stems, piston extension and head, powered and unpowered comparators and repeaters, redstone wire, standing and wall signs, tripwire and unlit redstone torch) fell back to the default apple item.
- Converted workspaces referencing modern `Blocks.MAGMA` emitted a non-existent 1.7.10 field or the default apple item.

## 2026.3-1.0.19.858-beta
### New Content
- Forge 1.7.10 OreDictionary-backed support for workspace tag elements. `ITEMS` and `BLOCKS` tags are flattened including nested tag references, registered during pre-initialization by a generated `<JavaModName>OreDictionary` helper, and exposed to recipes and procedures through a shared `getOres(String)` lookup. Common vanilla and Forge tag names map to conventional 1.7.10 ore-dictionary names.
### Changes
- Crafting recipes using `TAG:` ingredients register Forge `ShapedOreRecipe` or `ShapelessOreRecipe` instances, and smelting, blasting, smoking, campfire cooking, stone cutting and smithing templates expand tag inputs through the generated ore dictionary so any matching item can be used.
- `block_random_from_tag`, `item_random_from_tag` and block or item ore dictionary comparison helpers query the generated tag registry at runtime, while `block_is_tagged_in` recognizes direct entries and nested tag references.

## 2026.3-1.0.18.850-beta
### New Content
- 15 procedure blocks extending 1.7.10 coverage to 478 of the 506 core procedure blocks: `block_is_tagged_in` resolves workspace `BLOCKS` tag entries; the twelve `blockstate_*` and `block_set_*` boolean, integer, enum and direction helpers read and update block metadata through the generated `MCBlockState` holder; `entity_iteminoffhand` returns an empty stack; `item_show_totemlike_animation` is a side-effect-free no-op.
- Command argument templates (`cmdargs/`) for item, block state, literal and called-procedure arguments so modern command elements can be converted to 1.7.10 commands.
### Changes
- Converted tag elements from modern generators are handled safely instead of stopping the build: 1.7.10 has no data-pack registry, and a disabled tag specification keeps generation in sync with tag-bearing workspaces.
- Generated legacy compatibility covers modern sound types with closest 1.7.10 `soundType` fallbacks, resolves custom creative tabs by element name with lazily created icons, falls back from vendored `minecraft:heart_of_the_sea` item icons to `minecraft:ender_eye`, and binds common particle sprites from the element's `textures/particle` image.
### Fixes
Fixed 4 bug(s).
- Workspaces with tag, command or particle elements failed code generation or compilation on 1.7.10 because of incorrect block, item and block-state comparison helpers, empty item stack casts, look-angle and ray-tracing helpers, rain and underwater checks, missing potion, enchantment, direction, projectile renderer and villager trade imports.
- Converted mods with more potion effects and potion items than the 32 vanilla slots crashed on startup.
- Creative tabs crashed on the first frame when icons were read before blocks were registered, appeared empty because of a registry and element name mismatch, or failed when client initializers for key bindings, overlays and particles were inaccessible.
- Custom particles looked up sprites under the block atlas path and rendered with a missing texture.

## 2026.3-1.0.17.803-beta
### Fixes
Fixed 1 bug(s).
- Loading a world crashed when the workspace contained scheduled server work because generated tick and world listener classes were not accessible to the Forge event bus.

## 2026.3-1.0.16.802-beta
### New Content
- Five procedure blocks closing the remaining representable gaps on 1.7.10: `world_data_biomeat_tag` checks the biome at a position against common biome tag names through Forge's `BiomeDictionary` including overworld, Nether and End tags; `world_data_israided`, `block_is_waterloggable`, `entity_is_glowing` and `entity_is_elytra_flying` are constant-false predicates because those concepts do not exist in 1.7.10.
- The `player_critical_hit` event trigger, implemented with Forge's `AttackEntityEvent` and the vanilla 1.7.10 critical-hit condition. It exposes the damage modifier (1.5 for a critical hit, otherwise 1.0) and the `isvanillacritical` flag.
### Changes
- Procedure coverage is 463 of 506 core blocks and trigger coverage is 52 of 65 core triggers. The remaining 43 procedure blocks and 13 triggers stay unavailable because they depend on APIs absent from Forge 1.7.10, including numeric game rules.

## 2026.3-1.0.14.794-beta
### New Content
- Complete procedure and trigger coverage for everything Forge 1.7.10 can support: 458 procedure blocks and 51 event triggers, including world, block, inventory, entity, item, NBT, command, loot, parameter and return helpers.
- Ten procedure variable types with generated helper classes and mappings, plus mod element definitions for commands, GUIs, overlays, key bindings, achievements, potions, particles, projectiles, living entities, special entities, loot tables, structures, features, biomes, dimensions, villager professions and trades, attributes, game rules, custom code and item extensions.
- Generated GUI containers, inventory handling, entity renderers, AI tasks, biome and dimension registration, and world generation features wired into the mod base and element initializers.
- Mixin support embedded in the generated workspace build: a non-obfuscated Mixin jar, companion Mixin configuration and the Nether biome tweak used by generated dimensions.
### Changes
- The mod base uses a single unconditional mod instance, initializes GUIs only when GUI elements exist, and registers every generated element family from one guarded initialization sequence.
- Global variable support is initialized only when the workspace defines global variables, so workspaces without variables generate without template warnings.
### Fixes
Fixed 2 bug(s).
- Full workspace regeneration produced procedure and trigger classes that did not compile because configured block mappings, explicit imports and helper initializers were missing.
- Generated biomes and dimensions relied on features absent from the Forge 1.7.10 runtime, breaking portal teleportation, chunk providers and portal triggers.

## 2026.3-1.0.13.400-beta
### Fixes
Fixed 2 bug(s).
- Generated procedure classes lacked explicit imports for Minecraft and Forge types, so procedures referencing blocks, worlds, players, chat messages or explosions failed to compile.
- Vanilla block inputs such as oak stairs, glowstone and red mushroom block fell back to the default item instead of resolving through block mappings.

## 2026.3-1.0.12.397-beta
### New Content
- Procedure mod elements can be created, edited, saved and generated for Forge 1.7.10 workspaces.
- 208 procedure blocks covering control flow, world and block helpers, entity helpers, item helpers, math and vector operations.
- 42 event triggers registered through the Forge 1.7.10 event bus, with generated procedure entry points called during mod pre-initialization.
- Type, entity, enchantment, particle and game mode mappings for procedure code generation, together with local and global variable helpers.

## 2026.3-1.0.11.115-beta
### Changes
- Development client runs use a bounded G1 garbage-collected heap and lighter default display options, keeping the client responsive with lower memory use.
- Fishing rods keep their line out after casting until used again, and both idle and cast poses use the configured rod texture.
- Empty fluid buckets fall back to the vanilla empty bucket texture when no custom bucket texture is configured.
- New workspaces start with lighter display defaults in `run/options.txt` (render distance 5, fast graphics, mipmap level 2, vertical sync off). The defaults can be edited or removed from the workspace.
### Fixes
Fixed 4 bug(s).
- The development client became progressively slow and memory hungry and made the desktop stutter.
- Fishing rods displayed a missing-item texture.
- A cast fishing line snapped back immediately instead of staying out.
- Empty fluid buckets displayed a missing-item texture.

## 2026.3-1.0.10.108-beta
### Fixes
Fixed 6 bug(s).
- Normal plants with the default drop generated an invalid item reference, so workspaces containing them failed to compile and plants dropped nothing.
- Double plants rendered their top texture on both halves and ignored the configured bottom texture.
- Normal plant elements could not be opened in the editor after a workspace build failure because their potion effect data was missing.
- Generated fluids created their fluid stack before fluid registration and crashed during mod initialization.
- Enchantments restricted to swords could also be applied to axes.
- Shields could not be used to block because the generated item had no item use action.

## 2026.3-1.0.9.100-beta
### New Content
- Tool elements: pickaxes, axes, shovels, hoes, swords, shears and fishing rods are generated as native Forge 1.7.10 items with harvest level, durability, efficiency, damage, enchantability, repair items, block drops tier, rarity and creative tabs.
- Armor set elements: every enabled helmet, chestplate, leggings and boots piece is generated and registered as its own armor item with damage reduction, durability multiplier, enchantability, repair items, rarity and an armor layer texture path.
- Plant elements: normal, sapling, growable and double plants are generated as cross-shaped blocks with a placement ground rule, optional custom drops, experience, replaceability and flammability. Saplings grow into vanilla oak trees and double plants are emitted as single blocks.
- Fluid elements: each fluid comes with a flowing block, an optional bucket and a bucket fill handler, and supports density, viscosity, temperature, luminosity and flow rate settings.
- Recipe support covers shaped and shapeless crafting, smelting, blasting, smoking, campfire cooking, stone cutting and smithing inputs registered in the 1.7.10 recipe system. Blasting, smoking and campfire cooking become furnace recipes, while stone cutting and smithing become shapeless crafting recipes. Brewing recipes are skipped because Forge 1.7.10 has no data-driven brewing registry.
- Enchantment elements with level range, weight, treasure and villager-trade flags, supported items or slots and incompatibility lists.
- Potion effect elements with liquid colour, harmful flag, instant flag, maximum level and an optional inventory effect icon.
- Full Minecraft 1.7.10 block and item mapping sets with metadata variants, so elements and recipe ingredients can reference them.
- Custom elements referenced by creative tab icons, enchantment item lists and recipe ingredients resolve to their own registration holder for blocks, plants, tools, armor pieces and fluid buckets.
### Fixes
Fixed 1 bug(s).
- Blocks assigned the slime step sound failed to compile on Forge 1.7.10 because the generated reference pointed to a field that does not exist.

## 2026.3-1.0.8.28-beta
### New Content
- Generated workspaces select repositories from a network profile (`auto`, `official`, `cn`, `ru`), resolved once from the Gradle property `networkProfile` or the `MCREATOR_NETWORK_PROFILE` environment variable. The Mainland China profile routes Forge and Mojang artifacts through the BMCLAPI mirror and keeps the replaced hosts as trailing fallbacks, so artifacts absent from the mirror are still found.
### Changes
- The build chain uses Gradle 9.9.3 for the plugin wrapper and the generated-workspace wrapper.
- The workspace base declares `subversion: 1` so existing generated workspaces refresh their wrapper settings and receive the network profile scripts.

## 2026.3-1.0.6.19-beta
### Fixes
Fixed 1 bug(s).
- Generated blocks assigned the stone step sound referenced the non-existent `Block.GROUND` field and failed to compile.

## 2026.3-1.0.5.18-beta
### Fixes
Fixed 1 bug(s).
- Creative tab icons allocated a new `ItemStack` on every `getTabIconItem` call instead of reusing a cached instance.

## 2026.3-1.0.4.17-beta
### New Content
- Creative tabs with custom icons and optional search bars.
- Food item fields: nutrition, saturation, meat and always edible.
- A plain full-cube block with material, texture, hardness, resistance, step sound, creative tabs, harvest tool and level, light opacity and unbreakable options.
- The `tile.<modid>.<registryname>.name` localization key and the `en_US.lang` resource name required by 1.7.10.
### Fixes
Fixed 1 bug(s).
- Localized items generated `assets/<modid>/lang/en_us.lang`, which 1.7.10 does not load.

## 2026.3-1.0.2.15-beta
### Changes
- The generated 1.7.10 workspace uses RetroFuturaGradle 2.0.6 on Gradle 9.9.2 instead of ForgeGradle 1.2 on Gradle 4.4.1.
- The workspace runs Gradle on MCreator's modern JDK while compiling the mod with a Java 8 toolchain, detected locally or provisioned by Foojay.

## 2026.3-1.0.1.13-beta
### New Content
- Forge 1.7.10 generator skeleton with a basic item element.
- Template render smoke test for the mod class, item registry, item class and `mcmod.info`.
### Fixes
Fixed 1 bug(s).
- The render smoke test found no templates because it searched the generator root instead of the templates directory.
