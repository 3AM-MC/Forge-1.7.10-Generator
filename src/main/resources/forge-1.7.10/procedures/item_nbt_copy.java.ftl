<#include "mcitems.ftl">
{
    ItemStack _a = ${mappedMCItemToItemStackCode(input$a, 1)};
    ItemStack _b = ${mappedMCItemToItemStackCode(input$b, 1)};
    if (_a != null && _b != null && _a.hasTagCompound()) {
        _b.setTagCompound((NBTTagCompound) _a.getTagCompound().copy());
    }
}