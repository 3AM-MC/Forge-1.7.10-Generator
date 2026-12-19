/*@ItemStack*/((new Object() {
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
    public ItemStack pick(String tag) {
        if (tag == null) return null;
        java.util.List<ItemStack> _list = _ores(tag);
        if (_list == null || _list.isEmpty()) return null;
        ItemStack _s = _list.get(new java.util.Random().nextInt(_list.size()));
        return _s == null ? null : _s.copy();
    }
}).pick(${input$tag}))