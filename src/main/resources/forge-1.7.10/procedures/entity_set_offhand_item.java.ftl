<#-- Forge 1.7.10 has no offhand slot; the item is placed in the main hand instead. -->
<#include "mcitems.ftl">
if (${input$entity} instanceof EntityLivingBase) {
	ItemStack _offhandStack = ${mappedMCItemToItemStackCode(input$item, 1)}.copy();
	_offhandStack.stackSize = ${opt.toInt(input$amount)};
	((EntityLivingBase) ${input$entity}).setCurrentItemOrArmor(0, _offhandStack);
}
