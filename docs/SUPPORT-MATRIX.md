<img width="1000" alt="Forge 1.7.10 Generator banner" src="https://github.com/user-attachments/assets/feacbe29-0fc8-4242-ac07-9a3894e1339b" />

# Forge 1.7.10 Generator - Feature Support Matrix

## Document purpose

This document states what the Forge 1.7.10 generator supports relative to the
MCreator 2026.3 NeoForge feature set, and how faithfully each feature is
represented on Minecraft 1.7.10. It is intended for project planning, scope
review and expectation setting.

The levels describe implementation quality and implementation risk, not just
whether an option is visible in the editor. A template can exist and still be a
small compatibility shim, a metadata approximation, or a constant stub. Those
cases are listed explicitly below.

This is a support statement for the current snapshot. It is not a guarantee of
complete behavioural parity with the modern NeoForge generator. Every project
still needs normal build, client/server and gameplay acceptance testing.

## Applicable versions

| Item | Value |
| --- | --- |
| Generator | `forge-1.7.10` |
| Plugin | `generator-forge-1.7.10` |
| Plugin snapshot | `2026.3-1.0.36.971-beta` |
| MCreator target | `2026.3.48716`; the plugin also declares the `2026.3` line |
| Minecraft | `1.7.10` |
| Forge | `10.13.4.1614` |
| MCP mappings | `stable_12` |
| Generated Java target | Java 8 |
| Generated mod build chain | Gradle 9.9.3, RetroFuturaGradle 2.0.6, Shadow 9.2.2 |
| Mixin | 0.7.11, embedded and relocated in the generated production jar |

The matrix applies to elements generated with this plugin. It does not describe
hand-written mods, other generators or later Forge versions.

## Contents

1. [Support levels](#support-levels)
2. [Native API](#native-api)
3. [Mixin or other equivalent implementation](#mixin-or-other-equivalent-implementation)
4. [Downgraded/emulated support using alternative methods](#downgradedemulated-support-using-alternative-methods)
5. [Not implemented - very high effort](#not-implemented---very-high-effort)
6. [Not implemented - major rework required](#not-implemented---major-rework-required)
7. [Snapshot inventory and validation basis](#snapshot-inventory-and-validation-basis)

## Support levels

| Level | Name | Guidance |
| --- | --- | --- |
| 1 | **Native API** | **Safe to use within the stated limits.** Built on APIs that exist in Minecraft/Forge 1.7.10 or in generated plain Java code, without runtime injection. |
| 2 | **Mixin or other equivalent implementation** | **Usable, but test with the rest of the mod list.** Reaches into Minecraft through Mixin. |
| 3 | **Downgraded/emulated support using alternative methods** | **May be useful, but not equivalent to the modern feature.** The generated code expresses the intent with a 1.7.10 mechanism that has different semantics. Read the limitation before relying on it. |
| 4 | **Not implemented - very high effort** | **Not implemented.** The target platform lacks the underlying concept or would need a runtime-level redesign. Do not schedule it without a separate feasibility phase. |
| 5 | **Not implemented - major rework required** | **Not implemented.** Requires substantial new generator work, but is not blocked by a platform-level impossibility. |

“Native” in this document means native to 1.7.10/Forge. Several features that
are native on 1.7.10 are only a subset of their modern MCreator counterpart;
the tables state that subset.

## Native API

### Project, build and runtime infrastructure

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Generator plugin build | Full | Resource/template plugin archive. The root Gradle build uses Java 25, expands `plugin.json` and writes `build/dist/generator-forge-1.7.10.zip`. |
| Generated mod toolchain | Full | RetroFuturaGradle 2.0.6, Gradle 9.9.3 wrapper, Java 8 toolchain, Shadow 9.2.2, embedded/relocated Mixin 0.7.11. Java 17 may be needed for RetroFuturaGradle's one-time decompilation. |
| Mod metadata and language files | Full | FML `@Mod`, `mcmod.info` with `mcversion: "1.7.10"` and Forge dependency `[10.13.4.1614,)`, localized keys for generated elements. |
| Run tasks | Full | `runClient` and `runServer`. Before a run, saves containing a modern `DataVersion` marker are moved to `run/saves-incompatible-modern`, not deleted. |
| Network profiles | Adapted | `auto`, `official`, `cn` and `ru` select Maven mirrors for the generated Gradle build. `auto` probes official hosts first and selects a reachable mirror; the result is cached for 30 minutes. Wrapper distribution bootstrap still uses `services.gradle.org`. |

### Creative tabs

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Custom tabs | Native `CreativeTabs` | Name, icon, optional search bar. Items, tools, armor, plants and buckets can appear in multiple tabs. `hideTitle` is unsupported. The operator-blocks tab falls back to the vanilla search tab. |

### Items and item extensions

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Plain items and food | Native `Item` / `ItemFood` | Stack size, damage/durability, rarity, enchantability, item texture, creative tabs, one `onRightClickedOnBlock` procedure. Food supports nutrition, saturation, meat flag and always-edible flag. |
| Tool and weapon items | Native item classes | Pickaxe, axe, shovel/spade, hoe, sword, shears, fishing rod and shield. Configured harvest tier, durability, efficiency, damage, enchantability, rarity, repair items and tabs. Shield uses the 1.7.10 blocking action; there is no off-hand. |
| Armor sets | Native `ItemArmor` | Helmet, chestplate, leggings and boots with enable switches, icons, legacy layer textures, durability multiplier, per-piece reduction, enchantability, rarity, repair items and tabs. |
| Fuel extension | Native Forge `IFuelHandler` | Fixed or procedure-computed burn time with an optional condition. |
| Dispenser extension | Native vanilla dispenser registry | Optional condition, success consumption and replacement stack through `BehaviorDefaultDispenseItem`. No sound/particle customization. |

Item JSON/Blockbench models, ranged weapon item logic, inventory/use-tick
callbacks, attributes, music discs, tooltip procedures, custom item use
durations and item GUI opening are not generated.

### Blocks and tile entities

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Standard blocks | Native `Block` | Texture and per-face icons, material, hardness, resistance, step sound, luminance, harvest tool/level, unbreakable flag, multiple tabs. |
| Block callbacks | Native overrides | Right-click, block added, scheduled `updateTick`, redstone on/off, placement condition, destroyed by player and entity walked on. Redstone procedures run on state checks during add/neighbour updates, not edge-triggered callbacks. There is no random-tick callback. |
| Block GUI binding | Native GUI session | A right-click can open a bound generated GUI. When a right-click procedure is also configured, a sneak bypasses the GUI branch. |
| Inventory tile entity | Native `TileEntity` / `IInventory` | Fixed-size inventory, stack limit, NBT persistence and extra procedure-accessed NBT, drop-on-break and comparator output. No sided inventory automation predicates. |
| Converted-workspace block variants | Limited | Template branches exist for metadata properties, rotation, slabs, doors, trapdoors, fences, gates, stairs, walls, custom render IDs, inlay shapes and custom model names. These are legacy-workspace compatibility paths, not a general 1.7.10 blockstate system. |

See [Downgraded/emulated support](#downgradedemulated-support-using-alternative-methods)
for metadata states and models. A block-only project with no procedures should
be build-tested: the block template imports the generated `MCBlockState`
helper, while the helper is currently emitted only when procedures exist.

### Plants

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Normal cross plant | Native `BlockBush` | Custom `ItemBlock` item form, texture, ground blocks, replaceability, flammability, fire spread, drops, XP drop, step sound and brightness. |
| Sapling | Native `BlockSapling` | Grows a vanilla oak. Custom tree types and metadata tree-kind selection are not implemented. |
| Growable plant | Native `BlockBush` growth | Random-tick growth column with light check, chance, maximum height and allowed grounds. |
| Double plant | Native `BlockDoublePlant` | Separate top/bottom textures, two-block placement, drops and the vanilla bonemeal drop handler. |

No seed item is generated; the plant block and its `ItemBlock` form are
registered together. Bonemeal callbacks are not configurable procedures.
`suspiciousStew*` fields are accepted by the editor model but ignored.

### Fluids

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Flowing fluid block | Native `Fluid` + `BlockFluidClassic` | Still/flowing textures, material, luminosity, density, viscosity, temperature, rarity, resistance, flow rate and tick rate. Vanilla-Forge spread and conversion. |
| Fluid bucket | Native `ItemBucket` | Optional bucket item, empty/full icon, filling and source pickup through `FluidContainerRegistry` and `FillBucketEvent`. No fluid fog, tint, custom particles, bucket sounds, fire behaviour or callbacks. |

### Recipes

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Crafting | Native `GameRegistry` recipes | Shaped and shapeless recipes with stack count and ore-dictionary ingredients. Shaped recipes use the nine-slot editor grid and are trimmed to the occupied bounding box. |
| Smelting and cooking | Native furnace recipes | `Smelting`, `Blasting`, `Smoking` and `Campfire cooking` all register normal 200-tick furnace recipes with optional XP. |
| Compatible modern stations | Emulated as legacy recipes | `Stone cutting` and `Smithing` become shapeless crafting recipes. `Brewing` and unknown types are skipped with a generated comment. |

Unresolvable required ingredients or outputs skip the whole recipe with a
comment. Recipe groups, recipe-book categories, cooking-time overrides and
unlocking items are ignored.

### Enchantments

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Custom enchantment registration | Native `Enchantment` | Name, max level, weight, rarity/treasure settings, supported item slots and item predicates, incompatibilities, villager book availability. |
| Protection modifier | Native override | Non-zero `damageModifier` overrides `calcModifierDamage`, i.e. armor protection only. |

IDs are allocated from free entries in the 256-slot
`Enchantment.enchantmentsList`. Enchantability costs use the generated legacy
formulas. Supported item tags become `instanceof`/item checks; unknown tags are
ignored with a comment. Enchantment effects, loot generation, anvil cost,
curse flags and event-based behaviour are not generated.

### Potion effects and potions

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Custom potion effect metadata | Native `Potion` | Name, liquid/overlay color, harmful flag, instant flag, inventory icon and optional hiding of inventory effect text. IDs allocate from `Potion.potionTypes`, growing the table up to 127 by reflection. |
| Custom potion item | Native `ItemPotion` subclass | Drinkable bottle with custom liquid color and a fixed list of vanilla or custom effects with duration, amplifier, ambient and infinite options. Returns the empty vanilla bottle through vanilla logic. |

Custom effects are display/instant metadata only: no attribute modifiers, tick,
hurt or expiry callbacks. Potions have no splash, lingering or tipped-arrow
variants. `showParticles` is not implemented; the UI may still expose the field.

### Living entities

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Living entity classes | Native legacy base classes | Generated `EntityLivingBase` descendants choose tameable, breedable, named vanilla-AI, creature or mob-style bases. Taming, sitting, breeding predicate, child class and owner data are emitted where applicable. |
| Core stats and equipment | Native attributes | Width/height, step height, fire immunity, name, movement speed, health, attack damage, follow range, knockback resistance, armor base, XP drop, one mob drop and equipment slots 0–4. No off-hand. |
| Spawning | Native registration | Spawn egg, biome-restricted spawn entries with probability/min/max/creature type, dungeon hook, tracking range and optional spawn condition. |
| AI | Native vanilla task lists | Ride control, melee/ranged attack, target tasks and 22 selectable legacy AI task templates. Conditions can override `shouldExecute`/`continueExecuting` on selected tasks. Some vanilla-base AI restrictions apply. |
| Riding and combat | Native legacy mechanisms | `EntityAIControlledByPlayer`, standard arrow attack or a generated custom arrow subclass. Projectiles from the separate projectile element are not plugged into living entities. |
| Procedural hooks | Native overrides | Hurt, death, kill, fall, lightning, tick, player collision, right-click and spawn condition. |
| Renderer | Native legacy renderers | Fixed vanilla model/texture selection with `RenderBiped`/`RenderLiving`, `ModelBiped`/Steve fallback. Renderer is not a custom model/animation system. |

Custom entity models, animation controllers, render layers, scale/box
overrides, GeckoLib-style models, boss bars, inventories bound to living
entities, modern brain/vibration/raid systems are not generated.

### Projectiles and special entities

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Thrown projectile | Native `EntityThrowable` | Position, size, power, damage, knockback, critical particles, ignition, gravity/block-sticking switches, launch sound and item/snowball renderer. Impact callbacks for block, player and generic entity. |
| Boat-like special entity | Native `EntityBoat` | One classic wooden boat subclass, item wrapper, breaking drop and `RenderBoat`. All modern visual/type choices (`ChestBoat`, raft variants) collapse to this wooden boat without chest cargo or custom models. |

Projectile rendering is limited to `RenderSnowball` with a configured item;
there is no custom projectile model. Boats do not reproduce vanilla's full
water/placement collision validation.

### GUIs, HUD, input and client helpers

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| GUI screens and containers | Native `GuiContainer` + `Container` | Width/height/background, pause toggle, open/tick/close server procedures, buttons, image buttons, checkboxes, sliders, labels, images/sprites, editable text fields. |
| Slots and inventory | Standard vanilla slot classes | Optional inventory-backed GUI with generated slots and player inventory; a bound block's `IInventory` tile entity replaces the temporary `InventoryBasic`. Input item filter/placement condition, output rejection, shift transfer and slot events. Temporary contents drop on close. |
| State and events | Generated `SimpleNetworkWrapper` layer | Per-player server/gui state, client state and queued events. Button/slider/slot packets go client to server and are checked against the open container and block coordinates. Attribute changes; not a persistent inventory/capability framework. |
| Overlay / HUD | Native `RenderGameOverlayEvent` | Post-render HELMET layer only: background, images, sprites, labels and a living-entity preview. Anchors use a fixed 427×240 design reference and are not responsive to every GUI scale. |
| Key bindings | Raw LWJGL input events | Pressed/released procedures for supported keyboard and mouse button names while no screen is open. Deliberately not a registered `KeyBinding`; no Controls-menu remapping or conflict handling. Client thread only. |
| Custom particles | Native `EntityFX` | Custom sprite particle with position, velocity, size, age, gravity, color, scale and optional animated sheet. Spawn by generated class name on the client; not networked automatically. No collision or angular physics. |
| Custom attributes | Native Forge attributes | `RangedAttribute` registered on `EntityConstructing` for all entities, players or configured class list. No parent attribute, custom sync provider or attribute GUI. |
| Custom code class | Native plain Java | One editable generated class per code element, loaded at pre-init and registered on both Forge and FML event buses. |

Slot filters support a static item or a placement-disabling procedure only, not
NBT/count/tag filters. GUI state is session-local and cleared on close; client
state is not trusted by the generated network layer.

### Loot tables, commands, villager trades and achievements

| Feature | Scope | Implementation and limits |
| --- | --- | --- |
| Villager professions | Native `VillagerRegistry` | Numeric IDs from 100, skip registered IDs, display name and client profession skin; natural spawn registration. No point of interest, hat layer or zombified skin. |
| Villager trades | Native `MerchantRecipe` | Buy items/counts, output item/count and max uses on custom or mapped vanilla professions. All trades are available from the first tier; level, XP and price multiplier are ignored. |
| Commands | Native `CommandBase` / `ICommand` | Server commands, dedicated-only, singleplayer/LAN-only and client commands. Name, permission level and raw argument array are supported; no Brigadier argument tree or completion. |
| Gamerules | Native `GameRules` via `WorldEvent.Load` | Custom boolean or integer rule, inserted only when absent so saved world values survive. No modern category screen. |
| Achievements | Native legacy `Achievement` | Icon, title/description, task/challenge frame and parent hierarchy, registered in the legacy statistics system. Coordinates are automatic; missing icon falls back to a book. No rewards, triggers or advancement JSON. |

## Mixin or other equivalent implementation

**Usable, but test with the rest of the mod list.**

| Feature | Implementation | Limits |
| --- | --- | --- |
| Nether biome lookup for generated biomes | A generated `NetherBiomeMixin` injects at the return of `World.getBiomeGenForCoords` when the provider dimension is `-1` and returns the first generated biome flagged `spawnBiomeNether`. | Changes biome lookup only. It does not add Nether terrain, decoration, structures or spawn guarantees. The Mixin is bundled and relocated into the generated production jar. A biome list that does not actually request Nether spawning still emits a harmless no-op hook. |

All other non-trivial entries below are downgraded/emulated in plain Java and
do not use Mixin.

## Downgraded/emulated support using alternative methods

**May be useful, but not equivalent to the modern feature.**

### Biomes, dimensions and world generation

| Feature | Emulated method | Limits |
| --- | --- | --- |
| Custom biomes | Real `BiomeGenBase` instances with runtime IDs | IDs allocate from `40..127`, then `168..255`; exhausted IDs throw at startup. Ground/top blocks, heights, climate, colors, vanilla tree types and weighted spawn entries are supported. Custom trees, underwater/fog color, ambient particles and modern structure switches are not. |
| Biome generation selection | Vanilla `IChunkProvider` / `WorldProvider` wrappers | Normal, Nether and End modes delegate to vanilla terrain. Void produces only air with biomes and skylight. Custom terrain shape, noise, sea level, fill layers and aquifer are absent. |
| Dimension biome provider | Deterministic chunk-coordinate hash | Picks from the configured biome list with hell/sky/plains fallbacks. Not noise-based and not seed-dependent. |
| Dimension IDs and portals | Runtime ID allocation from `2`; generated portal/teleporter/igniter | Optional frameless portal block, dimensions allocated with legacy manager APIs, fixed return to Overworld from generated dimensions. Server-side safe landing search with small fallback platform. No configurable frame, portal tick procedure, sounds, particles or enter/leave events. |
| Nether-style biome lookup | Mixin bridge | See above. |
| Worldgen features | Plain `IWorldGenerator`, Forge weight 20 | Ore/scattered ore using `WorldGenMinable`, simple block, simple random patch, nested random patch, water/lava lake and no-op. Placement providers, height distributions, rarity, biome filters and a subset of block predicates are interpreted from feature XML. Unsupported types or targets fail generation instead of being silently replaced. |
| Structures | NBT palette stamping in a deterministic region grid | Reads `assets/<namespace>/structures/<path>.nbt` and places known palette blocks on a configurable candidate grid. Only stairs/log/slab/chest-like legacy metadata is derived. No block entities, entities, loot contents, jigsaw pools, terrain adaptation or gradient. |

### Blocks, metadata and models

| Feature | Emulated method | Limits |
| --- | --- | --- |
| Block properties and rotation | Generated `MCBlockState` metadata wrapper | Stores a schema and converts legacy 4-bit metadata to/from named values. Rotations, facing/axis and slab metadata are approximated; it is not 1.7.10-native blockstate JSON. |
| Non-cube shapes and custom render IDs | Converted-workspace template branches | Slabs, doors, trapdoors, fences, gates, stairs, walls, inlay/non-solid shapes and custom model renderer registration are present for converted data. They are not all exposed as stable new-element choices and carry the `MCBlockState` emission caveat above. |
| Legacy JSON models | `CustomModelRenderer` branch for render type 2 | Only for converted workspaces carrying model data; ordinary items use legacy texture icons and there is no general modern model loader. |

### Items, tags and loot

| Feature | Emulated method | Limits |
| --- | --- | --- |
| Gemstone/item/block tags | Generated `OreDictionary` initializer | Workspace tags flatten to ore-dictionary names; recipe and procedure helpers query this bridge. `generator.yaml` disables native tag data output. |
| Loot tables | Generated `WeightedRandomChestContent` pools and roll API | Only chest-type tables, tables with a loot modifier target, or names beginning `chests/`/`chest/` are wired to `ChestGenHooks`. Pools are flattened for vanilla hooks; roll counts remain available through the generated API. Block/entity/fishing tables are queryable only. No loot functions, conditions, bonus rolls, enchantment levels, silk touch, fortune or explosion decay. |
| Item cooldown helpers | Per-entity NBT timestamps | Setting a cooldown records data but does not enforce item use cooldown. No cross-mod synchronization. |
| Extended item/enchantment/nbt checks | Legacy helper templates | Enchantment support tags become item-class predicates. NBT uses `Entity.getEntityData()` and item stack serialization. Unsupported modern attributes, capabilities and off-hand operations are ignored or return fallback values. |

### Tools, potions and procedures

| Feature | Emulated method | Limits |
| --- | --- | --- |
| Fishing rod | Generated `ItemFishingRod` hook subclass | Temporarily substitutes a vanilla rod while the hook updates to preserve vanilla reeling/enchantment handling. Still a 1.7.10 rod, not modern fishing mechanics. |
| Procedure, trigger and variable library | 479 offered procedure templates, 53 triggers, 10 variable type definitions | Template count is not a support score. Many are direct 1.7.10 calls; some are polling/approximation triggers and some are constants or no-ops. |
| Event registration | Shared helper on both Forge and FML buses | Tick events use the FML bus in 1.7.10. Most hooks are not implicitly filtered to one side; procedures must handle client/server side. |
| Delayed procedure work | Generated `ServerWork.wait(ticks)` queue | Executes on server tick END; pending tasks are cleared on world unload and are not persisted. A constantly rescheduling zero-delay task can starve the tick loop. |
| Command argument helpers | Manual legacy string parsing | Raw tokens for strings, numbers, coordinates, booleans, resource names, messages, items, blockstates and simplified selectors. `~`/`^` are stripped, not relative/anchored coordinates. `@p` is the first online player, not the nearest. No Brigadier typing or completion. |
| Damage sources, attributes, NBT and entities | Mapping tables and generated helper bodies | Modern names are approximated or ignored. Attribute modifiers use legacy named UUID operations; missing attributes no-op. Riding sets a single mount/rider; off-hand helpers are not supported. |
| Advancement-like achievements | Legacy `Achievement` statistics | Task/challenge display only, no trigger conversion, rewards or `/advancement` semantics. |
| Checkbox initial state | Server evaluates condition when available | The server sends an authoritative value when the logic only depends on entity/world/coordinates; otherwise the client may estimate locally until toggled. Results outside that boundary should be tested. |

#### Confirmed constant or no-op procedure templates

The editor offers these templates, but their generated result is fixed:

| Procedure template | Generated behaviour |
| --- | --- |
| `block_is_waterloggable` | `false` |
| `entity_attackcooldown` | `1.0F` |
| `entity_attackcooldown_reset` | Empty body |
| `entity_is_elytra_flying` | `false` |
| `entity_is_glowing` | `false` |
| `entity_get_ticks_frozen` | `0` |
| `entity_get_percent_frozen` | `0.0F` |
| `entity_iteminoffhand` | `null` |
| `item_show_totemlike_animation` | Empty body |
| `world_data_israided` | `false` |

Other approximations include swimming as in-water plus sprinting, bubble
columns reduced to water checks, gamerules limited to the vanilla 1.7.10 rule
set, portal/custom projectiles separated from living-entity custom arrows, and
source helper variations that collapse to the same legacy event. See the
developer notes in the repository for trigger-specific rules.

### GUI, entity and client adaptations

| Feature | Emulated method | Limits |
| --- | --- | --- |
| GUI state machine | Generated session maps and packets | Supports the generated screen pattern only. State is not persistent inventory data and does not expose arbitrary screen/capability APIs. |
| Sliders / buttons / images | Vanilla widgets with generated IDs | Display conditions, callbacks and texture rows are supported. No arbitrary widget classes, rotation, tint, alpha or nine-slice rendering. |
| Overlay anchors | Fixed reference coordinates | Derived from a 427×240 layout. Wide/tall GUI scale combinations may not place right/bottom/center elements like modern responsive anchors. |
| Particles | Manual texture binding in `EntityFX.renderParticle` | Camera-aligned quads only. Saves/restores GL state and atlas binding, but has no collision, angular movement or per-particle render layer. |
| Player skin for custom villagers | Reflective client-only nested class | Reflection failure prints a stack trace. Only a single profession texture is registered. |

## Not implemented - very high effort

**Not implemented.** The legacy platform has no counterpart or it would require
a runtime rewrite beyond a normal generator feature.

| Area | Missing features |
| --- | --- |
| Modern registry and data-pack layer | JSON blockstates/models/item models, data-driven recipes, loot tables, advancements, predicates, tags, damage types, enchantment data, dialogue, trial spawners, dynamic registries and reloadable data packs. |
| Modern world generation | Custom noise settings, multi-noise biome sources, density functions, surface rules, carvers, aquifers, configured/placed feature JSON parity, jigsaw structures, structure templates with block-entity/entity NBT, terrain adaptation, structure sets and template pools. |
| Modern entity stack | Brain/sensor/behavior systems, GeckoLib-style models and animation controllers, render layers, custom entity model JSON, raid/vibration/sponge and fluid AI, entity attributes beyond the legacy table, off-hand and dual wielding, modern inventory/capability attachment. |
| Modern combat and items | Attack speed and cooldown, sweep/area mining, shields with disabling/off-hand, ranged weapon data components, custom item use animations/durations, armor toughness/knockback resistance/trim materials, smithing templates with real upgrade recipes. |
| Modern block systems | Arbitrary blockstate properties, waterlogging, block entity types/capabilities, chunk loaders, display entities, multiplayer-safe custom moving structures, per-property collision/render shapes and modern redstone edge semantics. |

## Not implemented - major rework required

**Not implemented.** Not blocked by a platform impossibility, but not provided
by the current templates. Plan a separate implementation phase if required.

| Area | Missing features |
| --- | --- |
| Dimensions and biomes | Seed-based continuous noise biome distribution, custom terrain generator/fillers/sea level, per-dimension portal frame rules, custom portal effects/sounds/particles, portal enter/leave callbacks, sky/fog/weather per-biome extensions, custom tree generators, cave-world spawning. |
| Worldgen features | Additional modern feature types and placement modifiers, tag-aware ore host targets, rule-based ore veins, random-patch nested feature types other than simple block/no-op, custom lake fluids and borders, full block predicate/property support. |
| Blocks / plants / fluids | Configurable plant bonemeal/growth callbacks beyond built-ins, custom plant models/seed items, custom fluid fog/tint/particles/sounds/callbacks, arbitrary render type and model definitions in new workspaces. |
| Items and equipment | JSON/Blockbench item models as a first-class feature, ranged weapons, GUI-bound item actions, inventory/use-tick callbacks, tool procedure hooks, custom attributes/modifiers on items, item information procedures, music discs, item cooldowns enforced by the item itself. |
| Enchantments and potions | Gameplay effect components/attribute modifiers, tick/hurt/expiry callbacks, particle/sound controls, splash/lingering/tipped-arrow potion variants, custom effect icons outside the inventory overlay, anvil costs and curse flags. |
| Loot and recipes | Non-chest automatic loot wiring, JSON-like pools/conditions/functions, enchantment levels and fortune/silk-touch/explosion decay, true smithing/stonecutting/brewing recipe types, cooking-time overrides, recipe categories and unlocking. |
| Entities and rendering | Complete modern entity classes and all callbacks, arbitrary model animation/scale/layers/transparency conditions, custom projectile shapes/explosion/potion payloads/pierce/bounce, chest-boat cargo and raft visuals, living-entity inventory/GUI integration. |
| GUIs, input and networking | Arbitrary custom screens and widgets, persistent custom containers/capabilities, tag/NBT/count slot filters, registered remappable `KeyBinding`s with Controls-menu integration, automatic variable or particle networking, modern packet abstraction. |
| Achievements / commands / villagers | Advancement triggers/rewards/JSON, generated achievement grant procedures, Brigadier argument trees/completion/predicates, villager point-of-interest/work sounds/hat layers/zombified textures, trade levels/XP/price multipliers, wandering trader integration. |
| Procedural coverage | Behaviour of the listed no-op/constant procedure templates, full modern selector grammar, true relative/anchored coordinates, modern attribute/gamerule/damage-source coverage, async world-independent scheduling and persistent scheduler tasks. |

## Snapshot inventory and validation basis

- The generator snapshot is `2026.3-1.0.36.971-beta`, targeting Minecraft
  `1.7.10` / Forge `10.13.4.1614`. The versions table above is the reference
  for this matrix.
- The resource tree contains 32 element definition files, 24 mapping datasets,
  479 offered procedure templates (486 procedure template files including seven
  internal `_` helpers), 53 trigger templates, 10 variable type definitions,
  22 legacy AI task templates and 13 generation utility templates.
- The project check task runs a static validator (YAML structure, FreeMarker
  syntax, referenced template existence) and a narrow mock render smoke test.
  It is not an MCreator launch test, a generated-mod compile test, or an
  exhaustive gameplay test.
- Source-level template inspection and generated-code review are the basis for
  the limits stated here. Normal acceptance testing should include generated
  mod build, dedicated-server launch where relevant, client rendering and
  interaction, save reload and testing alongside other mods for Mixin and
  legacy registry compatibility.
