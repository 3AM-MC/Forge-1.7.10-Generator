<#include "mcitems.ftl">
<#assign _rar = "common">
<#if field$rarity == "UNCOMMON"><#assign _rar = "uncommon"><#elseif field$rarity == "RARE"><#assign _rar = "rare"><#elseif field$rarity == "EPIC"><#assign _rar = "epic"></#if>
((new Object() {
    public boolean check(ItemStack stack) {
        return stack != null && stack.getRarity() == net.minecraft.item.EnumRarity.${_rar};
    }
}).check(${mappedMCItemToItemStackCode(input$item, 1)}))