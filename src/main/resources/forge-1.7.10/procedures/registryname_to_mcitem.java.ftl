/*@ItemStack*/(new Object() {
    public ItemStack get(String name) {
        if (name == null) return null;
        String _id = name.trim();
        if (_id.length() == 0) return null;
        int _meta = 0;
        int _hs = _id.indexOf('#');
        if (_hs >= 0) {
            try { _meta = Integer.parseInt(_id.substring(_hs + 1).trim()); } catch (Exception _e) { _meta = 0; }
            _id = _id.substring(0, _hs).trim();
        }
        if (_id.indexOf(':') < 0) _id = "minecraft:" + _id;
        try {
            Object _o = Item.itemRegistry.getObject(_id);
            if (_o instanceof Item) return new ItemStack((Item) _o, 1, _meta);
        } catch (Exception _e) { }
        return null;
    }
}).get(${input$registryname})