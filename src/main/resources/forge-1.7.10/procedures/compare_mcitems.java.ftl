<#include "mcitems.ftl">
<#assign _a = mappedMCItemToItemStackCode(input$a)>
<#assign _b = mappedMCItemToItemStackCode(input$b)>
<#assign aAir = _a?matches("new ItemStack\\(Blocks\\.(air|AIR), [0-9]+\\)")>
<#assign bAir = _b?matches("new ItemStack\\(Blocks\\.(air|AIR), [0-9]+\\)")>
<#if aAir && !bAir>
(((${_b}) == null) || ((${_b}).getItem() == null) || ((${_b}).stackSize <= 0))
<#elseif bAir && !aAir>
(((${_a}) == null) || ((${_a}).getItem() == null) || ((${_a}).stackSize <= 0))
<#elseif aAir && bAir>
true
<#else>
(((${_a}) == null) ? ((${_b}) == null) : (((${_b}) != null) && ((${_a}).getItem() == (${_b}).getItem()) && ((${_a}).getItemDamage() == (${_b}).getItemDamage())))
</#if>
