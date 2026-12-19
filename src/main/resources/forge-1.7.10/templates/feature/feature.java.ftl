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
                _baseY = _hmin + random.nextInt(_hmax - _hmin + 1);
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
            int y = _hmin + random.nextInt(_hmax - _hmin + 1);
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
            <#assign _veinTarget = "Blocks.stone">
            <#if _ruleType == "rule_test_tag_match">
                <#assign _tag = wgField(_rule, "tag", "")>
                <#if _tag?contains("nether")>
                    <#assign _veinTarget = "Blocks.netherrack">
                <#elseif _tag?contains("end")>
                    <#assign _veinTarget = "Blocks.end_stone">
                </#if>
            <#elseif _ruleType == "rule_test_block_match">
                <#assign _matchRaw = wgField(_rule, "block", "")>
                <#if _matchRaw?has_content>
                    <#assign _matchRef = wgBlockRef(_matchRaw)>
                    <#if _matchRef["ok"]>
                        <#assign _veinTarget = _matchRef["block"]>
                    </#if>
                </#if>
            <#elseif _ruleType == "rule_test_blockstate_match">
                <#assign _matchRaw = wgField(wgInput(_rule, "blockstate"), "block", "")>
                <#if _matchRaw?has_content>
                    <#assign _matchRef = wgBlockRef(_matchRaw)>
                    <#if _matchRef["ok"]>
                        <#assign _veinTarget = _matchRef["block"]>
                    </#if>
                </#if>
            </#if>
            <#assign _bref = wgBlockRef(_rawBlock)>
            <#if !_bref["ok"]>
                <#stop "The 1.7.10 generator has no block mapping for: " + _bref["raw"]>
            </#if>
            new net.minecraft.world.gen.feature.WorldGenMinable(${_bref["block"]}, ${_bref["meta"]}, ${_veinSize}, ${_veinTarget}).generate(world, random, x, y, z);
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
            y = _hmin + random.nextInt(_hmax - _hmin + 1);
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
            y = _hmin + random.nextInt(_hmax - _hmin + 1);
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
