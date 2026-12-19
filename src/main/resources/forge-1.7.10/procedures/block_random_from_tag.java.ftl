/*@BlockState*/((new Object() {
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
    public MCBlockState pick(String tag) {
        if (tag == null) return new MCBlockState(Blocks.air, 0);
        java.util.List<ItemStack> _list = _ores(tag);
        if (_list == null || _list.isEmpty()) return new MCBlockState(Blocks.air, 0);
        ItemStack _s = _list.get(new java.util.Random().nextInt(_list.size()));
        if (_s == null || _s.getItem() == null) return new MCBlockState(Blocks.air, 0);
        Block _b = Block.getBlockFromItem(_s.getItem());
        if (_s.getItem() instanceof net.minecraft.item.ItemBlock && ((net.minecraft.item.ItemBlock) _s.getItem()).field_150939_a != null) {
            _b = ((net.minecraft.item.ItemBlock) _s.getItem()).field_150939_a;
        }
        return new MCBlockState(_b == null ? Blocks.air : _b, _s.getItemDamage());
    }
}).pick(${input$tag}))