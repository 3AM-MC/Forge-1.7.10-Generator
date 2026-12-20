<#include "mcitems.ftl">
<#--
  Forge 1.7.10 has no data pack tags. Custom BLOCKS tags declared in the
  workspace are resolved at generation time into direct block comparisons.
  Tags that are not declared for blocks (for example item-only tags) evaluate
  to false, which matches the behaviour of an empty block tag.
-->
<#assign _tagText = (input$b?trim)?replace('"', '')?replace("'", "")>
<#assign _tagPath = _tagText?keep_after_last(":")>
<#assign _stateExpr = mappedBlockToBlockStateCode(input$a)>
<#assign _parts = []>
<#if w.getWorkspace()?? && w.getWorkspace().getTagElements()??>
    <#list w.getWorkspace().getTagElements() as _tag, _entries>
        <#-- TagElement and its entries are rendered through toString(); the
             workspace wrapper used by the generator does not expose their
             methods as template methods. -->
        <#assign _tagKey = _tag?string>
        <#if _tagKey?starts_with("BLOCKS:") && _tagKey?keep_after_last(":") == _tagPath>
            <#if _entries??>
                <#list _entries as _entry>
                    <#assign _entryName = _entry?string?keep_after("name=")?keep_before(", isManaged=")>
                    <#assign _candidate = mappedBlockToBlock(_entryName)>
                    <#if _candidate != "Blocks.air" && !_parts?seq_contains(_candidate)>
                        <#assign _parts += [_candidate]>
                    </#if>
                </#list>
            </#if>
        </#if>
    </#list>
</#if>
<#if _parts?size == 0>
/*@logic*/false
<#else>
/*@logic*/(new Object() {
    boolean test(MCBlockState state) {
        Block block = state == null ? Blocks.air : state.getBlock();
        return <#list _parts as _part>block == ${_part}<#if _part?has_next> || </#if></#list>;
    }
}.test(${_stateExpr}))
</#if>
