{
    if (!world.isRemote && world instanceof WorldServer) {
        MinecraftServer _server = ((WorldServer) world).func_73046_m();
        if (_server != null) {
            _server.getCommandManager().executeCommand(_server, ${input$command});
        }
    }
}
