/*@BlockState*/(new Object() {
    public MCBlockState get(String name) {
        if (name == null) return new MCBlockState(Blocks.air, 0);
        String _id = name.trim();
        if (_id.length() == 0) return new MCBlockState(Blocks.air, 0);
        int _meta = 0;
        int _hs = _id.indexOf('#');
        if (_hs >= 0) {
            try { _meta = Integer.parseInt(_id.substring(_hs + 1).trim()); } catch (Exception _e) { _meta = 0; }
            _id = _id.substring(0, _hs).trim();
        }
        if (_id.indexOf(':') < 0) _id = "minecraft:" + _id;
        try {
            Object _o = Block.blockRegistry.getObject(_id);
            if (_o instanceof Block) return new MCBlockState((Block) _o, _meta);
        } catch (Exception _e) { }
        return new MCBlockState(Blocks.air, 0);
    }
}).get(${input$registryname})