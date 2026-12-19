<#include "mcitems.ftl">
{
    ItemStack _stack = ${mappedMCItemToItemStackCode(input$item, 1)};
    if (_stack != null) {
        _stack.stackSize -= ${opt.toInt(input$amount)};
        if (_stack.stackSize < 0) {
            _stack.stackSize = 0;
        }
    }
}
