/*@String*/((new Object() {
    public String run(final World w, final double _x, final double _y, final double _z, final String cmd) {
        if (w == null || w.isRemote || !(w instanceof WorldServer) || cmd == null) return "";
        MinecraftServer _server = ((WorldServer) w).func_73046_m();
        if (_server == null) return "";
        final StringBuilder _out = new StringBuilder();
        net.minecraft.command.ICommandSender _sender = new net.minecraft.command.ICommandSender() {
            public String getCommandSenderName() { return "Server"; }
            public net.minecraft.util.IChatComponent func_145748_c_() { return new ChatComponentText("Server"); }
            public void addChatMessage(net.minecraft.util.IChatComponent _msg) { if (_msg != null) { _out.append(_msg.getUnformattedText()); } }
            public boolean canCommandSenderUseCommand(int _perm, String _name) { return _perm <= 4; }
            public net.minecraft.util.ChunkCoordinates getPlayerCoordinates() { return new net.minecraft.util.ChunkCoordinates((int) _x, (int) _y, (int) _z); }
            public World getEntityWorld() { return w; }
        };
        int _result = _server.getCommandManager().executeCommand(_sender, cmd);
        if (_out.length() > 0) return _out.toString();
        return String.valueOf(_result);
    }
}).run(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$command}))