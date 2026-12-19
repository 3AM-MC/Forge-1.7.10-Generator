<#include "mcitems.ftl">
{
    ItemStack _ist = ${mappedMCItemToItemStackCode(input$item, 1)};
    int _dmg = (int) (${input$amount});
    if (_ist != null && _dmg > 0 && _ist.attemptDamageItem(_dmg, new Random())) {
        _ist.stackSize--;
        if (_ist.stackSize < 0) { _ist.stackSize = 0; }
        _ist.setItemDamage(0);
    }
}