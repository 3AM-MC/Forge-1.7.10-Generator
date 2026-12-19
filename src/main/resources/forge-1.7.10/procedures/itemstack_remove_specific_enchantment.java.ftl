<#include "mcitems.ftl">
<#assign _enh = generator.map(field$enhancement, "enchantments")>
{
    ItemStack _is = ${mappedMCItemToItemStackCode(input$item, 1)};
    Enchantment _ench = ${_enh};
    if (_is != null && _ench != null) {
        java.util.Map<Enchantment, Integer> _enchantments = net.minecraft.enchantment.EnchantmentHelper.getEnchantments(_is);
        if (_enchantments != null && _enchantments.containsKey(_ench)) {
            _enchantments.remove(_ench);
            net.minecraft.enchantment.EnchantmentHelper.setEnchantments(_enchantments, _is);
        }
    }
}