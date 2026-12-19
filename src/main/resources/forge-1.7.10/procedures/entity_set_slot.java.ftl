<#include "mcitems.ftl">
if (${input$entity} instanceof EntityPlayer) {
    ItemStack _stack = ${mappedMCItemToItemStackCode(input$slotitem, 1)};
    if (_stack != null) {
        _stack.stackSize = (int) (${input$amount});
    }
    ((EntityPlayer) ${input$entity}).inventory.setInventorySlotContents((int) (${input$slotid}), _stack);
}
