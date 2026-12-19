# Forge 1.7.10 Generator for MCreator 2026.3

MCreator generator plugin for Minecraft Forge 1.7.10, targeting MCreator 2026.3
stable build `2026.3.48716`. The plugin declares support for the complete
`2026.3.x` line.

| Property | Value |
| --- | --- |
| Plugin id | `generator-forge-1.7.10` |
| Generator id | `forge-1.7.10` |
| Plugin version | `2026.3-1.0.12.397-beta` |
| Minecraft / Forge | `1.7.10` / `10.13.4.1614` |
| MCP mappings | channel `stable`, version `12` |
| Gradle for generated mods | Gradle 9.9.3 + RetroFuturaGradle 2.0.6 |
| Java for generated Gradle / MCreator | 25 (bundled MCreator JDK) |
| Java for plugin source build | 25 (Gradle 9.9.3 toolchain) |
| Java toolchain for the mod | 8 |
| License | CC BY-NC 4.0 (see `LICENSE`) |

The generator is published at `status: dev`. Supported element coverage:

- generator foundation, base mod class, `mcmod.info` and localization files;
- items, including food fields (nutrition, saturation, meat, always edible);
- creative tabs with custom icons and optional search bars;
- plain full-cube blocks with material, per-face textures, hardness,
  resistance, step sound, creative tabs, harvest tool and level, light opacity
  and unbreakable option;
- tools (pickaxe, axe, shovel, hoe, sword, shears, fishing rod, shield) with
  their material statistics, durability, repair items, rarity and creative
  tabs;
- armor sets, where every enabled helmet, chestplate, leggings and boots piece
  is registered on its own with armor values, durability multiplier,
  enchantability, repair items, rarity and an armor layer texture path;
- plants (normal, sapling, growable and two-block double plants) with a
  placement ground rule, optional drops, experience, flammability and separate
  top and bottom textures for double plants;
- fluids with a `BlockFluidClassic` block, an optional bucket and fill handler,
  and configurable density, viscosity, temperature, luminosity and flow rate;
- enchantments with level range, weight, treasure and villager-trade flags,
  supported item predicates or slots and an incompatibility list;
- potion effects with liquid colour, harmful flag, instant flag, maximum level
  and optional inventory HUD icon;
- crafting recipes (shaped and shapeless), smelting and furnace-based variants
  of blasting, smoking and campfire cooking, plus shapeless stand-ins for stone
  cutting and smithing;
- block and item mappings covering the full Minecraft 1.7.10 block and item
  sets, including metadata variants and the custom element types above.

Procedures and the event triggers listed in the procedure notes below are
supported, including their partial block set. Commands, dimensions, biomes,
entities, GUIs, block entities and inventories, loot tables, structures, world
generation and Mixin integration are not implemented yet.

## Element notes

- **Plants**: normal, sapling and growable plants are single cross-shaped
  blocks; `sapling` plants grow into a vanilla oak tree. `double` plants are
  two blocks tall: the lower half uses the bottom texture (or the top texture
  when the bottom texture is empty) and the upper half uses the top texture.
- **Shields** are durable items whose right-click use raises the shield and
  blocks damage through the Forge 1.7.10 item use action.
- **Fishing rods** use the configured item texture for both the idle and the
  cast icon. Casting spawns a hook owned by the custom rod; the line stays out
  until the next right-click reels it in.
- **Fluids**: an optional bucket uses the configured bucket texture, or the
  vanilla empty bucket texture when no custom bucket texture is set.
- **Recipes**: brewing is skipped because Forge 1.7.10 has no data-driven
  brewing registry. Recipe groups, recipe book categories and custom cooking
  times do not exist in 1.7.10 and are hidden.
- **Potion effects** are plain `Potion` instances registered in the vanilla
  potion table; the effect components and attribute modifiers of 2026.3 are
  not generated.
- Fields that have no Forge 1.7.10 equivalent are hidden in the element
  editors, so the generator never silently drops a configured behaviour.

## Why the build chain uses RetroFuturaGradle

MCreator 2026.3 is built with Java 25. Its Gradle synchronization action
(`net.mcreator.gradle.GradleSyncBuildAction`) is a Java 25 class file (major
version 69). Legacy Gradle versions used by ForgeGradle 1.2 (Gradle 4.4.1)
cannot parse or load this class, so a 1.7.10 workspace on the historical
ForgeGradle 1.2 chain fails during synchronization. ForgeGradle 1.2 also
resolves its artifacts from a build host that no longer answers.

The generated mod therefore uses **RetroFuturaGradle 2.0.6** on **Gradle
9.9.3**. Gradle 9.9.3 runs on MCreator's Java 25 runtime and can host MCreator's
synchronization action, while RetroFuturaGradle keeps the 1.7.10 build
semantics (MCP `stable`/`12`) and compiles and runs the mod with a **Java 8
toolchain**, so generated code stays Java 8 compatible. The one-time
decompilation step needs a Java 17 toolchain.

No MCreator "Java home override" to a JDK 8 is required. Leave the Gradle JVM at
MCreator's bundled JDK, or any JDK supported by Gradle 9.9.3.

## Requirements

1. **MCreator 2026.3 stable build `2026.3.48716`** or any later `2026.3.x`
   build. The plugin lists both the exact target build and the `2026.3.x` major
   version.
2. **JDK 25 toolchain** to compile the plugin. Gradle 9.9.3 itself can run on
   JDK 21+.
3. **A Java 8 toolchain** for compiling and running the generated 1.7.10 mod.
   Gradle detects a local JDK 8; if none is found, the Foojay toolchain resolver
   configured in the generated `settings.gradle` provisions one into the Gradle
   user home.
4. **Gradle 9.9.3** from the official `services.gradle.org` distribution. The
   wrapper downloads it on first use. Where that host is unreachable, the
   network profile described below redirects dependencies, not the distribution.

## Build the plugin

```bat
gradlew.bat check jar -g "caches/gradle-user-home"
```

`check` runs the generator validator and the template render smoke test before
`jar` packages the archive. The archive is written to:

```text
build/dist/generator-forge-1.7.10.zip
```

Run only the static generator validation with:

```bat
gradlew.bat validateGenerator -g "caches/gradle-user-home"
```

## Install

The build does not copy the archive anywhere. Copy
`build/dist/generator-forge-1.7.10.zip` into the MCreator plugins folder and
restart MCreator:

```text
{apps_root}/{mcreator_app_folder}/plugins/{plugin_id}.zip
```

## Create a workspace

1. Create a new MCreator workspace and select the **Forge for 1.7.10
   (10.13.4.1614)** generator.
2. Keep MCreator's Gradle Java home at the default bundled JDK. Gradle 9.9.3
   requires Java 17+; the Java 8 toolchain is handled by
   Gradle/RetroFuturaGradle.
3. Build the generated project with MCreator, or from the workspace folder with
   `gradlew.bat build`.

A workspace created with an earlier plugin build must be recreated, or its
`build.gradle`, `settings.gradle`, `gradle.properties` and `gradle/wrapper`
files replaced with the current workspace base.

The workspace base writes lighter first-run display defaults to
`run/options.txt` (render distance 5, fast graphics, mipmap level 2, vertical
sync off) so the development client launches smoothly on modest hardware. Edit
or remove that file to use your own video settings. The generated `runClient`
task uses a 512 MB to 2 GB G1-collected heap to keep memory use bounded while
developing.

## Network and repositories

Every generated workspace picks its repositories from a network profile, so a
build on a restricted network does not stay on unreachable hosts:

| Property | Value |
| --- | --- |
| Gradle property | `networkProfile` |
| Environment variable | `MCREATOR_NETWORK_PROFILE` |
| Accepted values | `auto`, `official`, `cn`, `ru` |
| Default | `auto` |

- `official` uses `repo.maven.apache.org`, `maven.minecraftforge.net`,
  `repo.spongepowered.org` and the GTNH Nexus for the RetroFuturaGradle plugin.
- `cn` puts the Aliyun, Tencent Cloud and Huawei Cloud mirrors in front and
  rewrites the Forge and Mojang repositories that RetroFuturaGradle registers to
  `https://bmclapi2.bangbang93.com/maven/`. The replaced addresses are kept as
  trailing fallback repositories, so an artifact the mirror does not carry is
  still found.
- `ru` inserts the GitVerse mirror in front of the central repositories.
- `auto` probes the official hosts first, then the mirror hosts, and uses the
  first profile that answers. The result is cached for 30 minutes in
  `caches/mcreator-network/profile.properties` inside the Gradle user home.

The profile is resolved once in `settings.gradle` and reused for
`pluginManagement` and for the project repositories. The build log starts with
one line that names the profile and how it was obtained:

```text
[network] profile=cn (probed)
```

`probed`, `cached`, `default` and `forced` say whether the value came from a
probe, from the cache file, from the built-in default or from an explicit
property. Override the decision for a single build with:

```bat
gradlew.bat build -PnetworkProfile=cn
```

## Localization

Generated keys follow the 1.7.10 lookup paths:

| Element | Generated key |
| --- | --- |
| Item / food item | `item.<modid>.<registryname>.name` |
| Block | `tile.<modid>.<registryname>.name` |
| Creative tab | `itemGroup.<modid>.<registryname>` |
| Plant | `tile.<modid>.<registryname>.name` |
| Tool | `item.<modid>.<registryname>.name` |
| Armor piece | `item.<modid>.<registryname>_helmet/chestplate/leggings/boots.name` |
| Fluid / fluid block / bucket | `fluid.<modid>.<registryname>`, `tile.<modid>.<registryname>.name`, `item.<modid>.<registryname>_bucket.name` |
| Enchantment | `enchantment.<modid>.<registryname>` |
| Potion effect | `potion.<modid>.<registryname>` |

The region part of the language file name must be upper case: 1.7.10 loads
`assets/<modid>/lang/en_US.lang` and `zh_CN.lang` only.

## Procedure and trigger notes

Procedure elements are supported through MCreator's standard `procedures/` and
`triggers/` template folders. The mod class calls the generated
`<JavaModName>Procedures.register()` during pre-initialization; triggered
procedures register their listener instances on `MinecraftForge.EVENT_BUS`,
while plain procedures stay callable static methods.

- Procedure blocks: 208 of the 506 core blocks have a 1.7.10 template and are
  available in the editor. Blocks without a template are intentionally not
  offered (they rely on APIs that 1.7.10 does not have).
- Triggers: 42 of the 65 core triggers have a 1.7.10 event template. Triggers
  without a template are intentionally not offered.
- Variables: local, session, world and map scopes are available through the
  generated `<JavaModName>Variables` helpers; player-persistent variables are
  implemented with Forge `IExtendedEntityProperties`.
- Block states are represented by the generated `MCBlockState` helper
  (vanilla `Block` + metadata), because 1.7.10 has no `BlockState` class.
- Types such as `Vec3`, `ActionResult` and `DamageSource` map to the closest
  1.7.10 equivalents; modern-only types (data components, capabilities, loot
  tables, datapack features and command contexts) remain unsupported.
- Block inputs of procedure blocks resolve through the generator block
  mapping regardless of whether the editor supplies an item value or an
  already mapped expression; generated procedure classes import the
  Minecraft and Forge types used by the supported blocks explicitly.
## Project layout

```text
plugin-branch-2026.3/
  build.gradle, settings.gradle, gradle.properties
  gradlew, gradlew.bat, gradle/wrapper/
  LICENSE, CHANGELOG.md
  docs/
    README.md
    NOTICE.txt
  tools/lib/                      bundled validator dependencies
  src/validator/java/             static generator validator and render smoke test
  src/main/resources/
    plugin.json
    forge-1.7.10/
      generator.yaml
      *.definition.yaml           mod element definitions
      mappings/                   name mappings and data lists
      templates/                  FreeMarker templates
      procedures/                 Blockly procedure block templates
      triggers/                   event trigger templates
      variables/                  variable scope templates
      utils/                      shared template helpers
      workspacebase/              Gradle project template for generated mods
        run/options.txt           lighter default developer client options
      workspace.gitignore
```

## Attribution

- Generator architecture follows the official `Fabric-Generator-MCreator`
  project; the 1.7.10 API templates and the build-chain migration pattern were
  derived from the `Generator-Forge-1.12.2` reference project.
- The generated mod build chain uses RetroFuturaGradle 2.0.6 (LGPL-2.1), fetched
  as a build-time Gradle plugin from the GT New Horizons Maven repository. No
  RetroFuturaGradle code is bundled in this plugin archive.
- MCreator is developed by Pylo (https://www.pylo.co/).

## License

CC BY-NC 4.0; see `LICENSE` and `docs/NOTICE.txt`.
