<img width="1000" alt="Forge 1.7.10 Generator banner" src="https://github.com/user-attachments/assets/feacbe29-0fc8-4242-ac07-9a3894e1339b" />

# Forge 1.7.10 Generator for MCreator 2026.3

A generator plugin that adds Minecraft Forge 1.7.10 mod development to
MCreator 2026.3. It targets MCreator 2026.3 stable build `2026.3.48716` and is
compatible with the `2026.3.x` line.

See the [Feature Support Matrix](SUPPORT-MATRIX.md) for supported element types,
procedures, triggers, world generation and known limitations. The matrix is the
authoritative description of what the generator implements and what it omits.

## Versions

| Item | Value |
| --- | --- |
| Plugin id | `generator-forge-1.7.10` |
| Generator id | `forge-1.7.10` |
| Plugin version | `2026.3-1.0.36.971-beta` |
| MCreator | `2026.3.48716`, compatible with `2026.3.x` |
| Minecraft / Forge | `1.7.10` / `10.13.4.1614` |
| MCP mappings | `stable` / `12` |
| Generated mod build chain | Gradle `9.9.3` + RetroFuturaGradle `2.0.6` |
| Generated mod Java target | Java `8` |
| Generator source build Java | Java `25` |

The generated mods use RetroFuturaGradle because the historical ForgeGradle
1.2 toolchain cannot run on the Java 25 runtime bundled with MCreator 2026.3.
The Gradle wrapper and MCreator's Gradle JVM may use Java 17 or newer; a Java 8
toolchain is used to compile and run the generated 1.7.10 mod. A Java 17
toolchain is additionally needed for RetroFuturaGradle's one-time
decompilation step. Missing toolchains are provisioned through the Foojay
resolver configured by the generated workspace.

## Build the plugin

Requirements: JDK 25 and network access to Maven repositories and the Gradle
distribution service.

```bat
gradlew.bat check jar
```

`check` runs the static generator validator and the template render smoke test.
The archive is written to `build/dist/generator-forge-1.7.10.zip`. To run only
the static validation use `gradlew.bat validateGenerator`.

## Install

Copy `build/dist/generator-forge-1.7.10.zip` into the MCreator plugins folder
and restart MCreator:

```text
{mcreator_root}/plugins/generator-forge-1.7.10.zip
```

No other files from this repository are needed at runtime.

## Create and build a workspace

1. In MCreator, create a new workspace and select **Forge for 1.7.10
   (10.13.4.1614)**.
2. Keep MCreator's Gradle Java home at a Java 17 or newer runtime (the bundled
   JDK is recommended). Do not point it at JDK 8.
3. Build the generated project in MCreator, or run `gradlew.bat build` in the
   workspace folder. The exported mod jar is written to `build/libs/`.

A workspace created by an earlier generator version must be recreated, or have
its workspace base files (`build.gradle`, `settings.gradle`,
`gradle.properties` and `gradle/wrapper/`) refreshed from the current
workspace.

## Network profiles

Generated workspaces can select their Maven repositories with a network
profile. The profile is resolved from the first available source:

1. Gradle property `-PnetworkProfile=...`
2. Environment variable `MCREATOR_NETWORK_PROFILE`
3. `networkProfile` in the workspace `gradle.properties`
4. Default `auto`, which probes the official hosts and candidate mirrors,
   selects the lowest-latency reachable probe result, and caches that result
   for 30 minutes in the Gradle user home.

Accepted values are `auto`, `official`, `cn` and `ru`. `cn` puts Chinese Maven
mirrors first and routes Forge and Mojang library downloads through BMCLAPI,
retaining the official repositories as fallbacks. `ru` adds the GitVerse
mirror. The Gradle distribution itself is always downloaded from the official
Gradle service; a mirror profile does not redirect the wrapper distribution.
The build log prints the selected profile once at configuration time.

## License

This plugin is distributed under the custom license
`LicenseRef-3AML-1.0`, which is not an OSI-approved open source license. The
license terms are in [LICENSE](../LICENSE). Third-party notices are in
[docs/NOTICE.txt](NOTICE.txt).
