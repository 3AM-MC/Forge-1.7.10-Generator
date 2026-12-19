<#include "mcitems.ftl">
{
    ItemStack _is = ${mappedMCItemToItemStackCode(input$item, 1)};
    String _name = ${input$tagName};
    if (_is != null && _name != null) {
        if (!_is.hasTagCompound()) { _is.setTagCompound(new NBTTagCompound()); }
        _is.getTagCompound().setString(_name, ${input$tagValue});
    }
}