<#include "mcitems.ftl">
{
    ItemStack _is = ${mappedMCItemToItemStackCode(input$item, 1)};
    String _name = ${input$tagName};
    ItemStack _val = ${mappedMCItemToItemStackCode(input$tagValue, 1)};
    if (_is != null && _name != null) {
        if (!_is.hasTagCompound()) { _is.setTagCompound(new NBTTagCompound()); }
        if (_val == null) {
            _is.getTagCompound().removeTag(_name);
        } else {
            NBTTagCompound _v = new NBTTagCompound();
            _val.writeToNBT(_v);
            _is.getTagCompound().setTag(_name, _v);
        }
    }
}