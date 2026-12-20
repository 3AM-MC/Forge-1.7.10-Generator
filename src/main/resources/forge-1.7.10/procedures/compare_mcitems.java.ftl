<#include "mcitems.ftl">
<#assign _a = mappedMCItemToItemStackCode(input$a)>
<#assign _b = mappedMCItemToItemStackCode(input$b)>
(((${_a}) == null) ? ((${_b}) == null) : (((${_b}) != null) && ((${_a}).getItem() == (${_b}).getItem()) && ((${_a}).getItemDamage() == (${_b}).getItemDamage())))
