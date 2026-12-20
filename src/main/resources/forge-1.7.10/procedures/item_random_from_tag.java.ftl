/*@ItemStack*/((new Object() {
    public ItemStack pick(String tag) {
        if (tag == null) return null;
        java.util.List<ItemStack> _list = ${package}.init.${JavaModName}OreDictionary.getOres(tag);
        if (_list == null || _list.isEmpty()) return null;
        ItemStack _s = _list.get(new java.util.Random().nextInt(_list.size()));
        return _s == null ? null : _s.copy();
    }
}).pick(${input$tag}))
