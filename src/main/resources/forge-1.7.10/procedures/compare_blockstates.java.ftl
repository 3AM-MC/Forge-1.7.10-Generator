<#include "mcitems.ftl">
<#assign _a = mappedBlockToBlockStateCode(input$a)>
<#assign _b = mappedBlockToBlockStateCode(input$b)>
(((${_a}) == null) ? ((${_b}) == null) : ((${_a}).equals(${_b})))
