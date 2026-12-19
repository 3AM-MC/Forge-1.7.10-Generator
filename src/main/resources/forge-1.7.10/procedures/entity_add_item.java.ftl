<#include "mcitems.ftl">
if (${input$entity} instanceof EntityPlayer) {
    ItemStack _stack = ${mappedMCItemToItemStackCode(input$item, 1)};
    if (_stack != null) {
        _stack.stackSize = (int) (${input$amount});
        ((EntityPlayer) ${input$entity}).inventory.addItemStackToInventory(_stack);
    }
}
