/*@BlockState*/((new Object() {
    public MCBlockState pick(String tag) {
        if (tag == null) return new MCBlockState(Blocks.air, 0);
        java.util.List<ItemStack> _list = ${package}.init.${JavaModName}OreDictionary.getOres(tag);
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
