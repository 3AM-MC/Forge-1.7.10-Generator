<#include "mcitems.ftl">
((new Object() {
    private java.util.List<ItemStack> _ores(String tag) {
        java.util.List<ItemStack> _l = net.minecraftforge.oredict.OreDictionary.getOres(tag);
        if (_l != null && !_l.isEmpty()) return _l;
        String _t = tag.trim();
        if (_t.length() == 0) return new java.util.ArrayList<ItemStack>();
        int _c = _t.indexOf(':');
        if (_c >= 0 && _c + 1 < _t.length()) _t = _t.substring(_c + 1);
        _l = net.minecraftforge.oredict.OreDictionary.getOres(_t);
        if (_l != null && !_l.isEmpty()) return _l;
        _t = _t.replace('/', '_').replace('-', '_').replace('.', '_').replace(':', '_');
        _l = net.minecraftforge.oredict.OreDictionary.getOres(_t);
        if (_l != null && !_l.isEmpty()) return _l;
        _l = net.minecraftforge.oredict.OreDictionary.getOres(_t.toLowerCase());
        return _l == null ? new java.util.ArrayList<ItemStack>() : _l;
    }
    public boolean check(ItemStack stack, String ore) {
        if (stack == null || ore == null || ore.trim().length() == 0) return false;
        java.util.List<ItemStack> _list = _ores(ore);
        for (int _i = 0; _i < _list.size(); _i++) {
            ItemStack _s = _list.get(_i);
            if (_s == null) continue;
            if (_s.getItem() == stack.getItem() && (_s.getItemDamage() == net.minecraftforge.oredict.OreDictionary.WILDCARD_VALUE || _s.getItemDamage() == stack.getItemDamage())) return true;
        }
        return false;
    }
}).check(${mappedMCItemToItemStackCode(input$a, 1)}, ${input$b}))