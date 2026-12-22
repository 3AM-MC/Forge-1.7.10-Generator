<#-- @formatter:off -->
<#--
  Forge 1.7.10 world generation feature.

  MCreator 2026.3 stores features as data-driven configured/placed feature
  definitions. Forge 1.7.10 has no feature registry, no codec based feature
  configuration and no worldgen JSON, so this backend implements the common
  feature types as a plain IWorldGenerator:

    - feature_ore / feature_scattered_ore: ore veins placed with WorldGenMinable
    - feature_simple_block: one block placed at the surface or height range
    - feature_random_patch_simple: a patch of one block state (flowers, grass)
    - feature_random_patch: a random patch around a nested simple block feature
    - feature_lake: water or lava lake placed with WorldGenLakes
    - feature_no_op: registers a generator that does nothing

  Placement steps that have a direct 1.7.10 meaning are honoured:
    - placement_count (constant or uniform int provider)
    - placement_height_range / placement_height_uniform / placement_height_triangular
      (constant, uniform and biased height providers with absolute, above-bottom
      and below-top anchors)
    - placement_rarity
    - restrictionBiomes (biome filter)
  Other placement modifiers do not exist in 1.7.10 and are ignored. Block
  state properties (facing, half, axis, ...) are not represented in the 1.7.10
  metadata model here; the block metadata comes from the selected block item.
  Feature types without a 1.7.10 equivalent stop generation with a clear
  message instead of silently producing an empty generator.
-->
<#include "/proc_worldgen_xml.ftl">
<#include "/procedures.java.ftl">
<#assign _xml = (data.featurexml!"")>
<#assign _feature = wgInput(_xml, "feature")>
<#assign _type = (featuretype!"")>
<#if !_type?has_content>
    <#assign _type = wgBlockType(_feature)>
</#if>
<#if _type == "" || !_feature?has_content>
    <#stop "The 1.7.10 feature generator requires a feature block in the feature definition">
</#if>
<#if _type == "feature_ore" || _type == "feature_scattered_ore" || _type == "feature_simple_block" || _type == "feature_random_patch_simple" || _type == "feature_random_patch" || _type == "feature_lake" || _type == "feature_no_op">
<#else>
    <#stop "Unsupported 1.7.10 feature type: " + _type + " (supported: ore, scattered_ore, simple_block, random_patch_simple, random_patch with a simple block, lake, no_op)">
</#if>
<#assign _cond = "">
<#if (data.generateCondition)?? && data.generateCondition?has_content>
    <#assign _cond = data.generateCondition>
</#if>
<#assign _biomes = []>
<#if (data.restrictionBiomes)??>
    <#assign _biomes = w.filterBrokenReferences(data.restrictionBiomes)>
</#if>
<#assign _biomeExprs = wgBiomeExprs(_biomes)>
<#assign _hasCustomBiome = _biomeExprs?join(" ")?contains("Biomes.")>
<#assign _hasCondition = _cond?has_content>
<#assign _hc = wgCount(_xml)>
<#assign _hh = wgHeight(_xml, "0", "63")>
<#assign _rarity = wgRarity(_xml)>
<#--
  Keep the declared height distribution separate from its bounds. Forge 1.7.10
  has no height provider API, so the generated generator implements the vanilla
  sampling rules for each supported provider family.
-->
<#assign _heightKind = "">
<#assign _heightCode = "0">
<#assign _heightParam = "0">
<#assign _heightRange = wgBlock(_xml, "placement_height_range")>
<#if _heightRange?has_content>
    <#assign _heightProvider = wgInput(_heightRange, "height")>
    <#if !_heightProvider?has_content>
        <#stop "The 1.7.10 feature generator requires a height provider in placement_height_range">
    </#if>
    <#assign _heightProviderType = wgBlockType(_heightProvider)>
    <#if _heightProviderType == "height_provider_constant">
        <#assign _heightKind = "constant">
        <#assign _heightCode = "0">
    <#elseif _heightProviderType == "height_provider_uniform">
        <#assign _heightKind = "uniform">
        <#assign _heightCode = "1">
    <#elseif _heightProviderType == "height_provider_trapezoid">
        <#assign _rawParam = wgField(_heightProvider, "plateau", "0")>
        <#if !_rawParam?matches("^[0-9]+$") || (_rawParam?number > 2147483647)>
            <#stop "Invalid plateau for a trapezoid height provider (expected a non-negative 32-bit integer): " + _rawParam>
        </#if>
        <#assign _heightKind = "trapezoid">
        <#assign _heightCode = "2">
        <#assign _heightParam = _rawParam?number?c>
    <#elseif _heightProviderType == "height_provider_biased_to_bottom" || _heightProviderType == "height_provider_very_biased_to_bottom">
        <#assign _rawParam = wgField(_heightProvider, "inner", "1")>
        <#if !_rawParam?matches("^[0-9]+$") || (_rawParam?number < 1) || (_rawParam?number > 2147483647)>
            <#stop "Invalid inner for a biased height provider (expected a positive 32-bit integer): " + _rawParam>
        </#if>
        <#assign _heightKind = (_heightProviderType == "height_provider_biased_to_bottom")?then("biased", "very_biased")>
        <#assign _heightCode = (_heightProviderType == "height_provider_biased_to_bottom")?then("3", "4")>
        <#assign _heightParam = _rawParam?number?c>
    <#else>
        <#stop "Unsupported height provider in a 1.7.10 feature definition: " + _heightProviderType + " (supported: constant, uniform, trapezoid, biased_to_bottom, very_biased_to_bottom)">
    </#if>
<#else>
    <#assign _uniformHeight = wgBlock(_xml, "placement_height_uniform")>
    <#assign _triangularHeight = wgBlock(_xml, "placement_height_triangular")>
    <#if _uniformHeight?has_content && _triangularHeight?has_content>
        <#stop "The 1.7.10 feature generator cannot combine placement_height_uniform and placement_height_triangular">
    </#if>
    <#if _uniformHeight?has_content>
        <#assign _heightKind = "uniform">
        <#assign _heightCode = "1">
    <#elseif _triangularHeight?has_content>
        <#assign _heightKind = "trapezoid">
        <#assign _heightCode = "2">
        <#assign _heightParam = "0">
    </#if>
</#if>
<#if _hh["set"] && !_heightKind?has_content>
    <#stop "The 1.7.10 feature generator could not resolve the declared height distribution">
</#if>

<#-- Random patch body shared by feature_random_patch_simple and feature_random_patch. -->
<#macro emitPatch rawBlock tries xzSpread ySpread conditionBlock>
        <#assign _bref = wgBlockRef(rawBlock)>
        <#if !_bref["ok"]>
            <#stop "The 1.7.10 generator has no block mapping for: " + _bref["raw"]>
        </#if>
        Block _block = ${_bref["block"]};
        int _meta = ${_bref["meta"]};
        int _tries = ${tries};
        int _xz = ${xzSpread};
        int _ys = ${ySpread};
        int _count = 1;
        {
            int _cmin = ${_hc["min"]};
            int _cmax = ${_hc["max"]};
            if (_cmax < _cmin) { int _ctmp = _cmin; _cmin = _cmax; _cmax = _ctmp; }
            if (_cmin < 1) { _cmin = 1; }
            if (_cmax < _cmin) { _cmax = _cmin; }
            _count = _cmin + random.nextInt(_cmax - _cmin + 1);
        }
        for (int _c = 0; _c < _count; _c++) {
            int x = chunkX * 16 + random.nextInt(16);
            int z = chunkZ * 16 + random.nextInt(16);
            if (!isBiomeAllowed(world, x, z)) {
                continue;
            }
            int _baseY;
            <#if _hh["set"]>
            {
                int _hmin = ${_hh["min"]};
                int _hmax = ${_hh["max"]};
                if (_hmax < _hmin) { int _htmp = _hmin; _hmin = _hmax; _hmax = _htmp; }
                if (_hmin < 1) { _hmin = 1; }
                if (_hmin > world.getHeight() - 2) { _hmin = world.getHeight() - 2; }
                if (_hmax < _hmin) { _hmax = _hmin; }
                if (_hmax > world.getHeight() - 2) { _hmax = world.getHeight() - 2; }
                _baseY = _sampleHeight(random, _hmin, _hmax, ${_heightCode}, ${_heightParam});
            }
            <#else>
            _baseY = world.getTopSolidOrLiquidBlock(x, z);
            </#if>
            int y = _baseY;
            if (y <= 0) {
                continue;
            }
            <#if _cond?has_content>
            if (!(<@procedureOBJToConditionCode object=_cond/>)) {
                continue;
            }
            </#if>
            for (int _t = 0; _t < _tries; _t++) {
                int px = x + random.nextInt(2 * _xz + 1) - _xz;
                int pz = z + random.nextInt(2 * _xz + 1) - _xz;
                int py;
                <#if _hh["set"]>
                py = _baseY + random.nextInt(2 * _ys + 1) - _ys;
                <#else>
                py = world.getTopSolidOrLiquidBlock(px, pz);
                </#if>
                if (py <= 0 || py >= world.getHeight()) {
                    continue;
                }
                <#if conditionBlock?? && conditionBlock?has_content>
                if (!(<#if wgPredicateSupported(conditionBlock)>${wgPredicate(conditionBlock, "px", "py", "pz")}<#else>true</#if>)) {
                    continue;
                }
                </#if>
                if (_block.canPlaceBlockAt(world, px, py, pz) && _block.canBlockStay(world, px, py, pz)) {
                    world.setBlock(px, py, pz, _block, _meta, 2);
                }
            }
        }
</#macro>

package ${package}.worldgen;

import java.util.Random;
import net.minecraft.block.Block;
import net.minecraft.init.Blocks;
import net.minecraft.world.World;
import net.minecraft.world.biome.BiomeGenBase;
import net.minecraft.world.chunk.IChunkProvider;
import cpw.mods.fml.common.IWorldGenerator;
<#if _hasCondition>
import ${package}.procedures.${_cond.getName()}Procedure;
</#if>
<#if _hasCustomBiome>
import ${package}.init.${JavaModName}Biomes;
</#if>

<#--
  ${_type} generator.
  Feature origin is chosen per chunk; biome restrictions, height ranges,
  counts and rarity come from the placed feature definition when present.
-->
public class ${name}FeatureGenerator implements IWorldGenerator {

    @Override
    public void generate(Random random, int chunkX, int chunkZ, World world, IChunkProvider chunkGenerator, IChunkProvider chunkProvider) {
        if (world.isRemote || ${(data.skipPlacement!false)?c}) {
            return;
        }
        <#if _rarity != "1">
        int _rarity = ${_rarity};
        if (_rarity > 1 && random.nextInt(_rarity) != 0) {
            return;
        }
        </#if>

        <#if _type == "feature_no_op">
        // No operation: the feature is intentionally empty.
        return;
        <#elseif _type == "feature_ore" || _type == "feature_scattered_ore">
        <#assign _veinSize = wgField(_feature, "size", "9")>
        <#assign _targets = wgBlocks(_feature, "ore_target")>
        <#if !_targets?has_content>
            <#stop "The 1.7.10 ore feature requires at least one ore target with a block">
        </#if>
        int _count = 1;
        {
            int _cmin = ${_hc["min"]};
            int _cmax = ${_hc["max"]};
            if (_cmax < _cmin) { int _ctmp = _cmin; _cmin = _cmax; _cmax = _ctmp; }
            if (_cmin < 1) { _cmin = 1; }
            if (_cmax < _cmin) { _cmax = _cmin; }
            _count = _cmin + random.nextInt(_cmax - _cmin + 1);
        }
        int _hmin = ${_hh["min"]};
        int _hmax = ${_hh["max"]};
        if (_hmax < _hmin) { int _htmp = _hmin; _hmin = _hmax; _hmax = _htmp; }
        if (_hmin < 1) { _hmin = 1; }
        if (_hmin > world.getHeight() - 2) { _hmin = world.getHeight() - 2; }
        if (_hmax < _hmin) { _hmax = _hmin; }
        if (_hmax > world.getHeight() - 2) { _hmax = world.getHeight() - 2; }
        for (int _c = 0; _c < _count; _c++) {
            int x = chunkX * 16 + random.nextInt(16);
            int y;
            <#if _hh["set"]>
            y = _sampleHeight(random, _hmin, _hmax, ${_heightCode}, ${_heightParam});
            <#else>
            // Without a height placement, retain the original uniform 0..63 ore fallback.
            y = _hmin + random.nextInt(_hmax - _hmin + 1);
            </#if>
            int z = chunkZ * 16 + random.nextInt(16);
            if (!isBiomeAllowed(world, x, z)) {
                continue;
            }
            <#if _cond?has_content>
            if (!(<@procedureOBJToConditionCode object=_cond/>)) {
                continue;
            }
            </#if>
            <#list _targets as target>
            <#assign _stateSel = wgInput(target, "state")>
            <#assign _rawBlock = wgField(_stateSel, "block", "")>
            <#assign _rule = wgInput(target, "target")>
            <#assign _ruleType = wgBlockType(_rule)>
            <#if _rawBlock?has_content>
            <#assign _veinTarget = "">
            <#if _ruleType == "rule_test_tag_match">
                <#assign _tag = wgField(_rule, "tag", "")>
                <#if !_tag?has_content>
                    <#stop "The 1.7.10 ore feature has a tag target without a declared tag name">
                </#if>
                <#stop "The 1.7.10 ore feature cannot generate a rule_test_tag_match target for tag '" + _tag + "': WorldGenMinable replaces one declared Block and Forge 1.7.10 has no tag-aware ore-host predicate. Use a block match or blockstate match target instead of guessing a host.">
            <#elseif _ruleType == "rule_test_block_match">
                <#assign _matchRaw = wgField(_rule, "block", "")>
                <#if !_matchRaw?has_content>
                    <#stop "The 1.7.10 ore feature has a block match target without a declared block">
                </#if>
                <#assign _matchRef = wgBlockRef(_matchRaw)>
                <#if !_matchRef["ok"]>
                    <#stop "The 1.7.10 ore feature has no block mapping for its replacement target: " + _matchRaw>
                </#if>
                <#assign _veinTarget = _matchRef["block"]>
            <#elseif _ruleType == "rule_test_blockstate_match">
                <#assign _matchRaw = wgField(wgInput(_rule, "blockstate"), "block", "")>
                <#if !_matchRaw?has_content>
                    <#stop "The 1.7.10 ore feature has a blockstate match target without a declared block">
                </#if>
                <#assign _matchRef = wgBlockRef(_matchRaw)>
                <#if !_matchRef["ok"]>
                    <#stop "The 1.7.10 ore feature has no block mapping for its replacement target: " + _matchRaw>
                </#if>
                <#assign _veinTarget = _matchRef["block"]>
            <#else>
                <#stop "Unsupported ore target rule in a 1.7.10 feature definition: " + _ruleType + " (supported: block match, blockstate match)">
            </#if>
            <#assign _bref = wgBlockRef(_rawBlock)>
            <#if !_bref["ok"]>
                <#stop "The 1.7.10 generator has no block mapping for: " + _bref["raw"]>
            </#if>
            new net.minecraft.world.gen.feature.WorldGenMinable(${_bref["block"]}, ${_bref["meta"]}, ${_veinSize}, ${_veinTarget}).generate(world, random, x, y, z);
            <#else>
            <#stop "The 1.7.10 ore feature target requires a block to place">
            </#if>
            </#list>
        }
        <#elseif _type == "feature_simple_block">
        <#assign _stateSel = wgInput(_feature, "block")>
        <#assign _rawBlock = wgField(_stateSel, "block", "")>
        <#if !_rawBlock?has_content>
            <#stop "The 1.7.10 simple block feature requires a block">
        </#if>
        int x = chunkX * 16 + random.nextInt(16);
        int z = chunkZ * 16 + random.nextInt(16);
        if (!isBiomeAllowed(world, x, z)) {
            return;
        }
        int y;
        <#if _hh["set"]>
        {
            int _hmin = ${_hh["min"]};
            int _hmax = ${_hh["max"]};
            if (_hmax < _hmin) { int _htmp = _hmin; _hmin = _hmax; _hmax = _htmp; }
            if (_hmin < 1) { _hmin = 1; }
            if (_hmin > world.getHeight() - 2) { _hmin = world.getHeight() - 2; }
            if (_hmax < _hmin) { _hmax = _hmin; }
            if (_hmax > world.getHeight() - 2) { _hmax = world.getHeight() - 2; }
            y = _sampleHeight(random, _hmin, _hmax, ${_heightCode}, ${_heightParam});
        }
        <#else>
        y = world.getTopSolidOrLiquidBlock(x, z);
        </#if>
        if (y <= 0 || y >= world.getHeight()) {
            return;
        }
        <#if _cond?has_content>
        if (!(<@procedureOBJToConditionCode object=_cond/>)) {
            return;
        }
        </#if>
        <#assign _bref = wgBlockRef(_rawBlock)>
        <#if !_bref["ok"]>
            <#stop "The 1.7.10 generator has no block mapping for: " + _bref["raw"]>
        </#if>
        Block _block = ${_bref["block"]};
        int _meta = ${_bref["meta"]};
        if (_block.canPlaceBlockAt(world, x, y, z) && _block.canBlockStay(world, x, y, z)) {
            world.setBlock(x, y, z, _block, _meta, 2);
        }
        <#elseif _type == "feature_random_patch_simple">
        <#assign _stateSel = wgInput(_feature, "block")>
        <#assign _rawBlock = wgField(_stateSel, "block", "")>
        <#if !_rawBlock?has_content>
            <#stop "The 1.7.10 random patch feature requires a block">
        </#if>
        <#assign _conditionBlock = wgInput(_feature, "condition")>
        <#if _conditionBlock?has_content && !wgPredicateSupported(_conditionBlock)>
        // Block predicate ${wgComment(wgBlockType(_conditionBlock))} has no direct 1.7.10 counterpart and is ignored.
        </#if>
        <@emitPatch rawBlock=_rawBlock tries=wgField(_feature, "tries", "128") xzSpread=wgField(_feature, "xzSpread", "7") ySpread=wgField(_feature, "ySpread", "3") conditionBlock=_conditionBlock/>
        <#elseif _type == "feature_random_patch">
        <#assign _inner = wgInput(_feature, "feature")>
        <#assign _innerType = wgBlockType(_inner)>
        <#if _innerType == "feature_no_op">
        // The nested feature is a no-op, so there is nothing to generate.
        <#elseif _innerType != "feature_simple_block">
            <#stop "Unsupported nested feature in a 1.7.10 random patch: " + _innerType + " (only simple_block and no_op are supported)">
        <#else>
        <#assign _stateSel = wgInput(_inner, "block")>
        <#assign _rawBlock = wgField(_stateSel, "block", "")>
        <#if !_rawBlock?has_content>
            <#stop "The 1.7.10 random patch feature requires a block">
        </#if>
        <@emitPatch rawBlock=_rawBlock tries=wgField(_feature, "tries", "128") xzSpread=wgField(_feature, "xzSpread", "7") ySpread=wgField(_feature, "ySpread", "3") conditionBlock=""/>
        </#if>
        <#elseif _type == "feature_lake">
        <#assign _fluidSel = wgInput(_feature, "fluid")>
        <#assign _fluidRaw = wgField(_fluidSel, "block", "")>
        <#assign _fref = wgBlockRef(_fluidRaw)>
        <#if !_fref["ok"]>
            <#stop "The 1.7.10 generator has no block mapping for: " + _fref["raw"]>
        </#if>
        <#assign _fluidBlock = _fref["block"]>
        <#if (_fluidBlock != "Blocks.water" && _fluidBlock != "Blocks.flowing_water" && _fluidBlock != "Blocks.lava" && _fluidBlock != "Blocks.flowing_lava")>
            <#stop "The 1.7.10 lake feature supports water and lava only (selected fluid: " + _fluidRaw + ")">
        </#if>
        <#assign _lakeBlock = (_fluidBlock == "Blocks.lava" || _fluidBlock == "Blocks.flowing_lava")?then("Blocks.lava", "Blocks.water")>
        int x = chunkX * 16 + random.nextInt(16);
        int z = chunkZ * 16 + random.nextInt(16);
        if (!isBiomeAllowed(world, x, z)) {
            return;
        }
        int y;
        <#if _hh["set"]>
        {
            int _hmin = ${_hh["min"]};
            int _hmax = ${_hh["max"]};
            if (_hmax < _hmin) { int _htmp = _hmin; _hmin = _hmax; _hmax = _htmp; }
            if (_hmin < 9) { _hmin = 9; }
            if (_hmin > world.getHeight() - 9) { _hmin = world.getHeight() - 9; }
            if (_hmax < _hmin) { _hmax = _hmin; }
            if (_hmax > world.getHeight() - 9) { _hmax = world.getHeight() - 9; }
            y = _sampleHeight(random, _hmin, _hmax, ${_heightCode}, ${_heightParam});
        }
        <#else>
        y = 8 + random.nextInt(Math.max(1, world.getHeight() - 16));
        </#if>
        if (y <= 8 || y >= world.getHeight()) {
            return;
        }
        <#if _cond?has_content>
        if (!(<@procedureOBJToConditionCode object=_cond/>)) {
            return;
        }
        </#if>
        // The 1.7.10 WorldGenLakes uses the vanilla grass/dirt/stone border; the configured border block is not applied.
        new net.minecraft.world.gen.feature.WorldGenLakes(${_lakeBlock}).generate(world, random, x, y, z);
        </#if>
    }

    /**
     * Samples the effective height range using the distribution declared by the
     * placed feature. The rules mirror the vanilla height providers: trapezoid
     * is the triangular provider with a zero-width plateau, and both biased
     * providers retain their declared inner width.
     */
    private static int _sampleHeight(Random random, int min, int max, int kind, int parameter) {
        if (max <= min || kind == 0) {
            return min;
        }
        int _range = max - min;
        if (kind == 1) {
            return min + random.nextInt(_range + 1);
        }
        if (kind == 2) {
            if (parameter >= _range) {
                return min + random.nextInt(_range + 1);
            }
            int _overhang = (_range - parameter) / 2;
            int _plateauSpan = _range - _overhang;
            return min + random.nextInt(_plateauSpan + 1) + random.nextInt(_overhang + 1);
        }
        if (kind == 3) {
            if (_range - parameter + 1 <= 0) {
                return min;
            }
            int _first = random.nextInt(_range - parameter + 1);
            return min + random.nextInt(_first + parameter);
        }
        if (kind == 4) {
            if (_range - parameter + 1 <= 0) {
                return min;
            }
            int _innerMax = min + parameter + random.nextInt(_range - parameter + 1);
            int _biasedMax = min + random.nextInt(_innerMax - min);
            return min + random.nextInt(_biasedMax - min + parameter);
        }
        return min;
    }

    private boolean isBiomeAllowed(World world, int x, int z) {
        <#if _biomeExprs?has_content>
        BiomeGenBase _biome = world.getBiomeGenForCoords(x, z);
        <#list _biomeExprs as biomeExpr>
        if (_biome == ${biomeExpr}) {
            return true;
        }
        </#list>
        return false;
        <#else>
        return true;
        </#if>
    }
}
<#-- @formatter:on -->
