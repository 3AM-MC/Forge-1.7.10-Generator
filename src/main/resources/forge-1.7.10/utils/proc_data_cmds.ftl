<#--
  Command argument helpers for the Forge 1.7.10 command parameter templates.

  Forge 1.7.10 has no Brigadier argument tree. The command_executed trigger
  exposes the raw parameter tokens of the executed command (event.parameters),
  so the command parameter procedure blocks read their values from that raw
  argument list instead. A parameter can be addressed by name (name=value,
  --name=value, name:value or name value) or by its zero based position when
  the parameter name is numeric. Selectors (@p, @r, @a, @e), entity ids, player
  and entity names are resolved against the running server.
-->
<#assign procCmdMethods>
    private java.util.List<String> _tokens(Object _args) {
        java.util.List<String> _raw = new java.util.ArrayList<String>();
        if (_args instanceof String[]) {
            String[] _arr = (String[]) _args;
            for (int _i = 0; _i < _arr.length; _i++) { if (_arr[_i] != null) { _raw.add(_arr[_i]); } }
        } else if (_args instanceof java.util.Collection) {
            for (Object _o : (java.util.Collection<?>) _args) { if (_o != null) { _raw.add(String.valueOf(_o)); } }
        } else if (_args instanceof String) {
            String[] _arr = ((String) _args).trim().split("\\s+");
            for (int _i = 0; _i < _arr.length; _i++) { if (_arr[_i].length() > 0) { _raw.add(_arr[_i]); } }
        } else if (_args instanceof java.util.Map) {
            for (java.util.Map.Entry<?, ?> _e : ((java.util.Map<?, ?>) _args).entrySet()) {
                if (_e.getValue() != null) { _raw.add(String.valueOf(_e.getKey())); _raw.add(String.valueOf(_e.getValue())); }
            }
        }
        return _raw;
    }
    private int _intName(String _name) {
        try { return Integer.parseInt(_name); } catch (Exception _e) { return -1; }
    }
    private int _locate(java.util.List<String> _raw, String _name) {
        int _num = _intName(_name);
        if (_num >= 0) { return _num < _raw.size() ? _num : -1; }
        for (int _i = 0; _i < _raw.size(); _i++) {
            String _t = _raw.get(_i);
            if (_t.equals(_name) || _t.equals("--" + _name) || _t.equals("-" + _name) || _t.equals("/" + _name)) {
                return _i + 1 < _raw.size() ? _i + 1 : -1;
            }
            if (_t.startsWith(_name + "=") || _t.startsWith("--" + _name + "=") || _t.startsWith(_name + ":")) { return _i; }
        }
        return -1;
    }
    private String _strip(String _t, String _name) {
        if (_t.startsWith("--" + _name + "=")) { return _t.substring(_name.length() + 3); }
        if (_t.startsWith(_name + "=")) { return _t.substring(_name.length() + 1); }
        if (_t.startsWith(_name + ":")) { return _t.substring(_name.length() + 1); }
        return _t;
    }
    private boolean _inline(String _t, String _name) {
        return _t.startsWith("--" + _name + "=") || _t.startsWith(_name + "=") || _t.startsWith(_name + ":");
    }
    private String _value(java.util.List<String> _raw, String _name) {
        int _num = _intName(_name);
        int _loc = _locate(_raw, _name);
        if (_loc < 0) { return (_num < 0 && !_raw.isEmpty()) ? _raw.get(0) : ""; }
        String _t = _raw.get(_loc);
        if (_num < 0 && _inline(_t, _name)) { return _strip(_t, _name); }
        return _t;
    }
    public String str(Object _args, String _name) { return _value(_tokens(_args), _name); }
    public String resource(Object _args, String _name) {
        String _t = _value(_tokens(_args), _name).trim().toLowerCase();
        if (_t.length() == 0) { return ""; }
        if (_t.indexOf(':') < 0) { _t = "minecraft:" + _t; }
        return _t;
    }
    public String message(Object _args, String _name) {
        java.util.List<String> _raw = _tokens(_args);
        if (_raw.isEmpty()) { return ""; }
        int _num = _intName(_name);
        int _loc = _locate(_raw, _name);
        if (_loc < 0) { _loc = _num >= 0 ? -1 : 0; }
        if (_loc < 0 || _loc >= _raw.size()) { return ""; }
        StringBuilder _sb = new StringBuilder();
        String _t = _raw.get(_loc);
        int _next = _loc + 1;
        if (_num < 0 && _inline(_t, _name)) { _sb.append(_strip(_t, _name)); } else { _sb.append(_t); }
        for (int _i = _next; _i < _raw.size(); _i++) {
            if (_sb.length() > 0) { _sb.append(' '); }
            _sb.append(_raw.get(_i));
        }
        return _sb.toString();
    }
    public double number(Object _args, String _name) {
        String _t = _value(_tokens(_args), _name).trim();
        if (_t.length() == 0) { return 0.0; }
        if (_t.charAt(0) == '~' || _t.charAt(0) == '^') { _t = _t.substring(1); }
        try { return Double.parseDouble(_t); } catch (Exception _e) { return 0.0; }
    }
    public boolean logic(Object _args, String _name) {
        String _t = _value(_tokens(_args), _name).trim().toLowerCase();
        return _t.equals("true") || _t.equals("t") || _t.equals("yes") || _t.equals("y") || _t.equals("1") || _t.equals("on");
    }
    public double coord(Object _args, String _name, int _axis) {
        java.util.List<String> _raw = _tokens(_args);
        if (_raw.isEmpty()) { return 0.0; }
        java.util.List<String> _parts = new java.util.ArrayList<String>();
        int _num = _intName(_name);
        int _start = -1;
        if (_num >= 0) {
            _start = _num;
        } else {
            int _loc = _locate(_raw, _name);
            if (_loc >= 0) {
                String _t = _raw.get(_loc);
                String _sub = _inline(_t, _name) ? _strip(_t, _name) : _t;
                for (String _s : _sub.trim().split(" +")) { if (_s.length() > 0 && _parts.size() < 3) { _parts.add(_s); } }
                _start = _loc + 1;
            } else {
                _start = 0;
            }
        }
        for (int _i = _start; _i >= 0 && _i < _raw.size() && _parts.size() < 3; _i++) {
            for (String _s : _raw.get(_i).trim().split(" +")) { if (_s.length() > 0 && _parts.size() < 3) { _parts.add(_s); } }
        }
        String _tok = _axis < _parts.size() ? _parts.get(_axis) : "";
        if (_tok.length() == 0) { return 0.0; }
        if (_tok.charAt(0) == '~' || _tok.charAt(0) == '^') { _tok = _tok.substring(1); }
        try { return Double.parseDouble(_tok); } catch (Exception _e) { return 0.0; }
    }
    public ItemStack item(Object _args, String _name) {
        String _t = _value(_tokens(_args), _name).trim();
        if (_t.length() == 0) { return null; }
        int _meta = 0;
        int _hs = _t.lastIndexOf('#');
        if (_hs >= 0) {
            try { _meta = Integer.parseInt(_t.substring(_hs + 1)); _t = _t.substring(0, _hs); } catch (Exception _e) { _meta = 0; }
        }
        String _id = _t.indexOf(':') < 0 ? "minecraft:" + _t : _t;
        try {
            Object _o = Item.itemRegistry.getObject(_id);
            if (_o instanceof Item) { return new ItemStack((Item) _o, 1, _meta); }
        } catch (Exception _e) { }
        try {
            Item _it = Item.getItemById(Integer.parseInt(_t));
            if (_it != null) { return new ItemStack(_it, 1, _meta); }
        } catch (Exception _e) { }
        return null;
    }
    public MCBlockState blockstate(Object _args, String _name) {
        String _t = _value(_tokens(_args), _name).trim();
        int _meta = 0;
        int _br = _t.indexOf('[');
        if (_br >= 0) { _t = _t.substring(0, _br); }
        int _hs = _t.indexOf('#');
        if (_hs >= 0) {
            try { _meta = Integer.parseInt(_t.substring(_hs + 1).trim()); } catch (Exception _e) { _meta = 0; }
            _t = _t.substring(0, _hs);
        }
        _t = _t.trim();
        Block _b = null;
        if (_t.length() > 0) {
            try {
                Object _o = Block.blockRegistry.getObject(_t.indexOf(':') < 0 ? "minecraft:" + _t : _t);
                if (_o instanceof Block) { _b = (Block) _o; }
            } catch (Exception _e) { }
            if (_b == null) {
                try { _b = Block.getBlockById(Integer.parseInt(_t)); } catch (Exception _e) { }
            }
        }
        return new MCBlockState(_b == null ? Blocks.air : _b, _meta);
    }
    public java.util.List<Entity> many(Object _args, String _name) {
        java.util.List<Entity> _res = new java.util.ArrayList<Entity>();
        String _t = _value(_tokens(_args), _name).trim();
        MinecraftServer _srv = MinecraftServer.getServer();
        if (_srv == null || _t.length() == 0) { return _res; }
        java.util.List<Entity> _players = new java.util.ArrayList<Entity>();
        try { for (Object _o : _srv.getConfigurationManager().playerEntityList) { if (_o instanceof Entity) { _players.add((Entity) _o); } } } catch (Exception _e) { }
        if (_t.equals("@a")) { _res.addAll(_players); return _res; }
        if (_t.equals("@e")) {
            try { for (World _w : _srv.worldServers) { for (Object _o : _w.loadedEntityList) { if (_o instanceof Entity && !_res.contains(_o)) { _res.add((Entity) _o); } } } } catch (Exception _e) { }
            return _res;
        }
        if (_t.equals("@p")) { if (!_players.isEmpty()) { _res.add(_players.get(0)); } return _res; }
        if (_t.equals("@r")) { if (!_players.isEmpty()) { _res.add(_players.get(new java.util.Random().nextInt(_players.size()))); } return _res; }
        if (_t.startsWith("@")) { return _res; }
        try {
            int _id = Integer.parseInt(_t);
            try { for (World _w : _srv.worldServers) { Entity _en = _w.getEntityByID(_id); if (_en != null && !_res.contains(_en)) { _res.add(_en); } } } catch (Exception _e) { }
            if (!_res.isEmpty()) { return _res; }
        } catch (Exception _e) { }
        for (Entity _p : _players) { if (_p.getCommandSenderName().equalsIgnoreCase(_t)) { _res.add(_p); return _res; } }
        try {
            for (World _w : _srv.worldServers) {
                for (Object _o : _w.loadedEntityList) {
                    if (_o instanceof Entity) {
                        Entity _en = (Entity) _o;
                        if (_en.getCommandSenderName().equalsIgnoreCase(_t) || _en.getUniqueID().toString().equalsIgnoreCase(_t)) { _res.add(_en); return _res; }
                    }
                }
            }
        } catch (Exception _e) { }
        return _res;
    }
    public Entity entity(Object _args, String _name) {
        java.util.List<Entity> _l = many(_args, _name);
        return _l.isEmpty() ? null : _l.get(0);
    }
</#assign>
<#macro cmdString _param>((new Object() {${procCmdMethods}
}).str(arguments, "${_param?js_string}"))</#macro>
<#macro cmdMessage _param>((new Object() {${procCmdMethods}
}).message(arguments, "${_param?js_string}"))</#macro>
<#macro cmdResource _param>((new Object() {${procCmdMethods}
}).resource(arguments, "${_param?js_string}"))</#macro>
<#macro cmdNumber _param>((new Object() {${procCmdMethods}
}).number(arguments, "${_param?js_string}"))</#macro>
<#macro cmdLogic _param>((new Object() {${procCmdMethods}
}).logic(arguments, "${_param?js_string}"))</#macro>
<#macro cmdCoord _param _axis>((new Object() {${procCmdMethods}
}).coord(arguments, "${_param?js_string}", ${_axis?c}))</#macro>
<#macro cmdItem _param>((new Object() {${procCmdMethods}
}).item(arguments, "${_param?js_string}"))</#macro>
<#macro cmdBlockState _param>((new Object() {${procCmdMethods}
}).blockstate(arguments, "${_param?js_string}"))</#macro>
<#macro cmdEntity _param>((new Object() {${procCmdMethods}
}).entity(arguments, "${_param?js_string}"))</#macro>
<#macro cmdEntities _param>((new Object() {${procCmdMethods}
}).many(arguments, "${_param?js_string}"))</#macro>
