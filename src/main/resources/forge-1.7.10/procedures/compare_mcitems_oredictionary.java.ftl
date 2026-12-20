<#include "mcitems.ftl">
((new Object() {
    public boolean check(ItemStack stack, String ore) {
        if (stack == null || ore == null || ore.trim().length() == 0) return false;
        java.util.List<ItemStack> _list = ${package}.init.${JavaModName}OreDictionary.getOres(ore);
        for (int _i = 0; _i < _list.size(); _i++) {
            ItemStack _s = _list.get(_i);
            if (_s == null) continue;
            if (_s.getItem() == stack.getItem() && (_s.getItemDamage() == net.minecraftforge.oredict.OreDictionary.WILDCARD_VALUE || _s.getItemDamage() == stack.getItemDamage())) return true;
        }
        return false;
    }
}).check(${mappedMCItemToItemStackCode(input$a, 1)}, ${input$b}))
