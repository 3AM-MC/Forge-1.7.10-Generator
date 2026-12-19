<#--
  FreeMarker helpers for reading MCreator 2026.3 feature Blockly XML.

  Forge 1.7.10 has no data-driven world generation (no configured/placed
  feature registry, no pack metadata), so the feature generator templates
  read the feature definition from the Blockly XML directly and emit plain
  Java world generators. These helpers extract nested blocks and fields from
  that XML without requiring an XML parser in the template.
-->
<#include "/mcitems.ftl">

<#--
  Returns the balanced <block ...>...</block> element that starts at or after
  fromIndex, or an empty string when no complete element can be found.
-->
<#function wgBlockFrom xml fromIndex>
<#if (!(xml??) || !xml?has_content || (fromIndex < 0) || (fromIndex >= (xml?length)))>
    <#return "">
  </#if>
  <#assign openStart = xml?index_of("<block", fromIndex)>
  <#if openStart < 0>
    <#return "">
  </#if>
  <#assign pos = openStart>
  <#assign depth = 0>
  <#list 0..400 as _i>
    <#assign no = xml?index_of("<block", pos)>
    <#assign nc = xml?index_of("</block>", pos)>
    <#if nc < 0>
      <#break>
    </#if>
    <#if (no >= 0 && no < nc)>
      <#assign depth = depth + 1>
      <#assign pos = no + 6>
    <#else>
      <#assign depth = depth - 1>
      <#assign pos = nc + 8>
      <#if depth == 0>
        <#return xml?substring(openStart, pos)>
      </#if>
    </#if>
  </#list>
  <#return "">
</#function>

<#-- First block of the given Blockly type inside xml, or an empty string. -->
<#function wgBlock xml type>
  <#if !(xml??) || !xml?has_content>
    <#return "">
  </#if>
  <#assign open = "<block type=\"" + type + "\"">
  <#assign idx = xml?index_of(open)>
  <#if idx < 0>
    <#return "">
  </#if>
  <#assign result = wgBlockFrom(xml, idx)>
  <#return result>
</#function>

<#-- All blocks of the given Blockly type inside xml, in document order. -->
<#function wgBlocks xml type>
  <#assign out = []>
  <#if !(xml??) || !xml?has_content>
    <#return out>
  </#if>
  <#assign open = "<block type=\"" + type + "\"">
  <#assign pos = 0>
  <#list 0..80 as _i>
    <#assign idx = xml?index_of(open, pos)>
    <#if idx < 0>
      <#break>
    </#if>
    <#assign blk = wgBlockFrom(xml, idx)>
    <#if !blk?has_content>
      <#break>
    </#if>
    <#assign out = out + [blk]>
    <#assign pos = idx + blk?length>
  </#list>
  <#return out>
</#function>

<#-- Blockly type attribute of a block element, or an empty string. -->
<#function wgBlockType blockXml>
  <#if !(blockXml??) || !blockXml?has_content>
    <#return "">
  </#if>
  <#assign m = blockXml?matches("^<block[^>]*type=\"([^\"]+)\"")>
  <#if m?has_content>
    <#return m?first?groups[1]>
  </#if>
  <#return "">
</#function>

<#-- First nested block of the named value input inside blockXml, or an empty string. -->
<#function wgInput blockXml name>
  <#if !(blockXml??) || !blockXml?has_content>
    <#return "">
  </#if>
  <#assign open = "<value name=\"" + name + "\">">
  <#assign idx = blockXml?index_of(open)>
  <#if idx < 0>
    <#return "">
  </#if>
  <#assign result = wgBlockFrom(blockXml, idx + open?length)>
  <#return result>
</#function>

<#-- Value of a field that is a direct child of blockXml (first match), or default. -->
<#function wgField blockXml name default="">
  <#if !(blockXml??) || !blockXml?has_content>
    <#return default>
  </#if>
  <#assign m = blockXml?matches("<field name=\"" + name + "\">([^<]*)</field>")>
  <#if m?has_content>
    <#assign v = m?first?groups[1]?trim>
    <#if v?has_content>
      <#return v>
    </#if>
  </#if>
  <#return default>
</#function>

<#-- Value of a field inside the named input block, or default. -->
<#function wgInputField blockXml inputName fieldName default="">
  <#assign inputBlock = wgInput(blockXml, inputName)>
  <#assign result = wgField(inputBlock, fieldName, default)>
  <#return result>
</#function>

<#-- True when the checkbox-like field equals TRUE. -->
<#function wgChecked blockXml name>
  <#return wgField(blockXml, name, "FALSE") == "TRUE">
</#function>

<#-- Escapes a plain text value for a Java string literal in a comment. -->
<#function wgComment text>
  <#return (text!"")?replace("*/", "* /")>
</#function>

<#--
  Renders biome restriction entries to plain Java expression strings.
  BiomeEntry prints its mapped Java expression (for example BiomeGenBase.plains
  or a generated biome initializer field); plain strings pass through unchanged.
-->
<#function wgBiomeExprs biomes>
  <#assign out = []>
  <#if biomes??>
    <#list biomes as biome>
      <#assign out = out + ["${biome}"]>
    </#list>
  </#if>
  <#return out>
</#function>

<#-- Vertical anchor block (constant, above bottom, below top) to a Java int expression. -->
<#function wgAnchor anchorBlock default="64">
  <#if !(anchorBlock??) || !anchorBlock?has_content>
    <#return default>
  </#if>
  <#if anchorBlock?contains("vertical_anchor_absolute")>
    <#return "(" + wgField(anchorBlock, "value", default) + ")">
  <#elseif anchorBlock?contains("vertical_anchor_above_bottom")>
    <#return "(" + wgField(anchorBlock, "value", "0") + ")">
  <#elseif anchorBlock?contains("vertical_anchor_below_top")>
    <#return "(world.getHeight() - " + wgField(anchorBlock, "value", "0") + ")">
  </#if>
  <#return default>
</#function>

<#--
  Height range requested by the placement chain.
  Returns a hash with "set" (boolean), "min" and "max" (Java int expressions).
  Defaults to 0..63 when the XML carries no supported height placement.
-->
<#function wgHeight xml defaultMin="0" defaultMax="63">
  <#assign result = {"set": false, "min": defaultMin, "max": defaultMax}>
  <#if !(xml??) || !xml?has_content>
    <#return result>
  </#if>
  <#assign rangeBlock = wgBlock(xml, "placement_height_range")>
  <#if rangeBlock?has_content>
    <#assign provider = wgInput(rangeBlock, "height")>
    <#if provider?has_content>
      <#if provider?contains("height_provider_constant")>
        <#assign anchor = wgInput(provider, "value")>
        <#assign value = wgAnchor(anchor, defaultMin)>
        <#assign result = {"set": true, "min": value, "max": value}>
      <#elseif (provider?contains("height_provider_uniform") || provider?contains("height_provider_biased_to_bottom") || provider?contains("height_provider_very_biased_to_bottom") || provider?contains("height_provider_trapezoid"))>
        <#assign minAnchor = wgInput(provider, "min")>
        <#assign maxAnchor = wgInput(provider, "max")>
        <#assign result = {"set": true, "min": wgAnchor(minAnchor, defaultMin), "max": wgAnchor(maxAnchor, defaultMax)}>
      </#if>
    </#if>
    <#return result>
  </#if>
  <#assign uniformBlock = wgBlock(xml, "placement_height_uniform")>
  <#if !uniformBlock?has_content>
    <#assign uniformBlock = wgBlock(xml, "placement_height_triangular")>
  </#if>
  <#if uniformBlock?has_content>
    <#assign minAnchor = wgInput(uniformBlock, "min")>
    <#assign maxAnchor = wgInput(uniformBlock, "max")>
    <#assign result = {"set": true, "min": wgAnchor(minAnchor, defaultMin), "max": wgAnchor(maxAnchor, defaultMax)}>
  </#if>
  <#return result>
</#function>

<#--
  Placement count (placement_count with a constant or uniform int provider).
  Returns a hash with "set" (boolean), "min" and "max" (Java int expressions).
-->
<#function wgCount xml>
  <#assign result = {"set": false, "min": "1", "max": "1"}>
  <#if !(xml??) || !xml?has_content>
    <#return result>
  </#if>
  <#assign countBlock = wgBlock(xml, "placement_count")>
  <#if !countBlock?has_content>
    <#return result>
  </#if>
  <#assign provider = wgInput(countBlock, "count")>
  <#if !(provider??) || !provider?has_content>
    <#return result>
  </#if>
  <#if provider?contains("int_provider_constant")>
    <#assign value = wgField(provider, "value", "1")>
    <#assign result = {"set": true, "min": value, "max": value}>
  <#elseif provider?contains("int_provider_uniform")>
    <#assign result = {"set": true, "min": wgField(provider, "min", "1"), "max": wgField(provider, "max", "1")}>
  </#if>
  <#return result>
</#function>

<#-- Placement rarity (1 in N chance per attempt), or 1 when absent. -->
<#function wgRarity xml>
  <#if !(xml??) || !xml?has_content>
    <#return "1">
  </#if>
  <#assign rarityBlock = wgBlock(xml, "placement_rarity")>
  <#if rarityBlock?has_content>
    <#return wgField(rarityBlock, "rarity", "1")>
  </#if>
  <#return "1">
</#function>

<#--
  Resolves a block selector value read from feature XML (a data list name such
  as Blocks.IRON_ORE, Blocks.TALLGRASS#1 or CUSTOM:MyBlock) to 1.7.10 block and
  metadata expressions. Returns a hash: ok (boolean), block, meta, raw.
  The blocksitems mapping provides the 1.7.10 Java expression for every data
  list entry; values that already are Java expressions are accepted as-is.
-->
<#function wgBlockRef raw>
  <#assign r = ((raw!"")?trim)>
  <#if !r?has_content>
    <#return {"ok": false, "block": "Blocks.air", "meta": "0", "raw": r}>
  </#if>
  <#if r?starts_with("CUSTOM:")>
    <#return {"ok": true, "block": mappedBlockToBlock(r), "meta": "0", "raw": r}>
  </#if>
  <#assign mapped = generator.map(r, "blocksitems", 0)>
  <#if (mapped?? && mapped?has_content && mapped?string != r)>
    <#assign mappedStr = mapped?string>
    <#if (mappedStr != "Items.apple" || r == "Items.APPLE")>
      <#return {"ok": true, "block": mappedBlockToBlock(mappedStr), "meta": mappedBlockToMeta(mappedStr), "raw": r}>
    </#if>
  </#if>
  <#if r?matches("^Blocks\\.[a-z][A-Za-z0-9_]*#?[0-9]*$")>
    <#return {"ok": true, "block": mappedBlockToBlock(r), "meta": mappedBlockToMeta(r), "raw": r}>
  </#if>
  <#return {"ok": false, "block": "Blocks.air", "meta": "0", "raw": r}>
</#function>

<#-- Offset expression used by block predicates. -->
<#function wgOffset posExpr offset>
  <#if (offset == "0" || offset == "" || offset == "0.0")>
    <#return "(" + posExpr + ")">
  </#if>
  <#return "(" + posExpr + " + (" + offset + "))">
</#function>

<#--
  Java boolean expression approximating a BlockPredicate block at (px, py, pz).
  Unsupported predicates degrade to true (no filtering) and are reported by
  wgPredicateSupported so the template can emit a comment.
-->
<#function wgPredicate predicateXml px="x" py="y" pz="z">
  <#if !(predicateXml??) || !predicateXml?has_content>
    <#return "true">
  </#if>
  <#assign ptype = wgBlockType(predicateXml)>
  <#if ptype == "block_predicate_is_air">
    <#return "world.isAirBlock(" + px + ", " + py + ", " + pz + ")">
  <#elseif ptype == "block_predicate_true">
    <#return "true">
  <#elseif (ptype == "block_predicate_solid" || ptype == "block_predicate_replaceable" || ptype == "block_predicate_would_survive" || ptype == "block_predicate_matching_blocks" || ptype == "block_predicate_matching_fluids" || ptype == "block_predicate_has_sturdy_face" || ptype == "block_predicate_inside_world")>
    <#assign qx = wgOffset(px, wgField(predicateXml, "x", "0"))>
    <#assign qy = wgOffset(py, wgField(predicateXml, "y", "0"))>
    <#assign qz = wgOffset(pz, wgField(predicateXml, "z", "0"))>
    <#if ptype == "block_predicate_solid">
      <#return "world.getBlock(" + qx + ", " + qy + ", " + qz + ").getMaterial().isSolid()">
    <#elseif ptype == "block_predicate_replaceable">
      <#return "world.getBlock(" + qx + ", " + qy + ", " + qz + ").isReplaceable(world, " + qx + ", " + qy + ", " + qz + ")">
    <#elseif ptype == "block_predicate_would_survive">
      <#assign blockXml = wgInput(predicateXml, "block")>
      <#assign rawBlock = wgField(blockXml, "block", "")>
      <#if rawBlock?has_content>
        <#assign bref = wgBlockRef(rawBlock)>
        <#if bref["ok"]>
          <#assign blockExpr = bref["block"]>
          <#return "((" + blockExpr + ").canPlaceBlockAt(world, " + qx + ", " + qy + ", " + qz + ") && (" + blockExpr + ").canBlockStay(world, " + qx + ", " + qy + ", " + qz + "))">
        </#if>
      </#if>
      <#return "true">
    <#elseif ptype == "block_predicate_matching_blocks">
      <#assign setXml = wgInput(predicateXml, "blockSet")>
      <#if (setXml?has_content && setXml?contains("block_holderset_list"))>
        <#assign listBlock = wgBlock(setXml, "block_holderset_list")>
        <#assign matches = listBlock?matches("<field name=\"block[0-9]+\">([^<]*)</field>")>
        <#if matches?has_content>
          <#assign terms = []>
          <#list matches as m>
            <#assign rawBlock = m?groups[1]?trim>
            <#if rawBlock?has_content>
              <#assign bref = wgBlockRef(rawBlock)>
              <#if bref["ok"]>
                <#assign terms = terms + ["world.getBlock(" + qx + ", " + qy + ", " + qz + ") == " + bref["block"]]>
              </#if>
            </#if>
          </#list>
          <#if terms?has_content>
            <#return "(" + terms?join(" || ") + ")">
          </#if>
        </#if>
      </#if>
      <#return "true">
    <#elseif ptype == "block_predicate_matching_fluids">
      <#return "world.getBlock(" + qx + ", " + qy + ", " + qz + ").getMaterial().isLiquid()">
    <#elseif ptype == "block_predicate_has_sturdy_face">
      <#assign dir = wgField(predicateXml, "direction", "DOWN")>
      <#if dir == "UP">
        <#assign ny = "(" + py + " + 1)">
        <#assign nx = "(" + px + ")">
        <#assign nz = "(" + pz + ")">
      <#elseif dir == "NORTH">
        <#assign ny = "(" + py + ")">
        <#assign nx = "(" + px + ")">
        <#assign nz = "(" + pz + " - 1)">
      <#elseif dir == "SOUTH">
        <#assign ny = "(" + py + ")">
        <#assign nx = "(" + px + ")">
        <#assign nz = "(" + pz + " + 1)">
      <#elseif dir == "WEST">
        <#assign ny = "(" + py + ")">
        <#assign nx = "(" + px + " - 1)">
        <#assign nz = "(" + pz + ")">
      <#elseif dir == "EAST">
        <#assign ny = "(" + py + ")">
        <#assign nx = "(" + px + " + 1)">
        <#assign nz = "(" + pz + ")">
      <#else>
        <#assign ny = "(" + py + " - 1)">
        <#assign nx = "(" + px + ")">
        <#assign nz = "(" + pz + ")">
      </#if>
      <#return "world.getBlock(" + nx + ", " + ny + ", " + nz + ").isNormalCube()">
    <#elseif ptype == "block_predicate_inside_world">
      <#return "(" + qy + " >= 0 && " + qy + " < world.getHeight())">
    </#if>
    <#return "true">
  <#elseif ptype == "block_predicate_not">
    <#assign inner = wgInput(predicateXml, "condition")>
    <#return "!(" + wgPredicate(inner, px, py, pz) + ")">
  <#elseif (ptype == "block_predicate_all_of" || ptype == "block_predicate_any_of")>
    <#assign parts = []>
    <#list 0..15 as _i>
      <#assign inner = wgInput(predicateXml, "condition" + _i?c)>
      <#if !inner?has_content>
        <#break>
      </#if>
      <#assign parts = parts + [wgPredicate(inner, px, py, pz)]>
    </#list>
    <#if parts?has_content>
      <#if ptype == "block_predicate_all_of">
        <#return "(" + parts?join(" && ") + ")">
      <#else>
        <#return "(" + parts?join(" || ") + ")">
      </#if>
    </#if>
    <#return "true">
  </#if>
  <#return "true">
</#function>

<#-- True when wgPredicate produces a faithful expression for this predicate block. -->
<#function wgPredicateSupported predicateXml>
  <#if !(predicateXml??) || !predicateXml?has_content>
    <#return true>
  </#if>
  <#assign ptype = wgBlockType(predicateXml)>
  <#if (ptype == "block_predicate_is_air" || ptype == "block_predicate_true" || ptype == "block_predicate_solid" || ptype == "block_predicate_replaceable" || ptype == "block_predicate_would_survive" || ptype == "block_predicate_matching_blocks" || ptype == "block_predicate_matching_fluids" || ptype == "block_predicate_has_sturdy_face" || ptype == "block_predicate_inside_world")>
    <#if ptype == "block_predicate_matching_blocks">
      <#assign setXml = wgInput(predicateXml, "blockSet")>
      <#return setXml?has_content && setXml?contains("block_holderset_list")>
    </#if>
    <#return true>
  <#elseif ptype == "block_predicate_not">
    <#assign inner = wgInput(predicateXml, "condition")>
    <#return wgPredicateSupported(inner)>
  <#elseif (ptype == "block_predicate_all_of" || ptype == "block_predicate_any_of")>
    <#list 0..15 as _i>
      <#assign inner = wgInput(predicateXml, "condition" + _i?c)>
      <#if !inner?has_content>
        <#break>
      </#if>
      <#if !wgPredicateSupported(inner)>
        <#return false>
      </#if>
    </#list>
    <#return true>
  </#if>
  <#return false>
</#function>
