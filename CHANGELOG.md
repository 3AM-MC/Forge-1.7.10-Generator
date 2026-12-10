# Changelog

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
