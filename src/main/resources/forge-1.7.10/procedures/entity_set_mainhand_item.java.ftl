<#include "mcitems.ftl">
if (${input$entity} instanceof EntityPlayer) {
    EntityPlayer _player = (EntityPlayer) ${input$entity};
    ItemStack _stack = ${mappedMCItemToItemStackCode(input$item, 1)};
    if (_stack != null) {
        _stack.stackSize = (int) (${input$amount});
    }
    _player.inventory.setInventorySlotContents(_player.inventory.currentItem, _stack);
}
