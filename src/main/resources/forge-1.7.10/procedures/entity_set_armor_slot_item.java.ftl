<#include "mcitems.ftl">
if (${input$entity} instanceof EntityLivingBase) {
    ((EntityLivingBase) ${input$entity}).setCurrentItemOrArmor(4 - (int) (${input$slotid}), ${mappedMCItemToItemStackCode(input$item, 1)});
}
