<#include "mcitems.ftl">
<#assign _enh = generator.map(field$enhancement, "enchantments")>
{
    ItemStack _is = ${mappedMCItemToItemStackCode(input$item, 1)};
    Enchantment _ench = ${_enh};
    if (_is != null && _is.getItem() != null && _ench != null) {
        _is.addEnchantment(_ench, Math.max(1, (int) (${input$level})));
    }
}