<#include "mcitems.ftl">
{
    ItemStack _is = ${mappedMCItemToItemStackCode(input$item, 1)};
    if (_is != null) {
        _is.setStackDisplayName(${input$displayname});
    }
}