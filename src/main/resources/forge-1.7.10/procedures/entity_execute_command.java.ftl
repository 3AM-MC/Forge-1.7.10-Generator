{
    Entity _ent = ${input$entity};
    if (_ent != null && !_ent.worldObj.isRemote && _ent.worldObj instanceof WorldServer) {
        MinecraftServer _server = ((WorldServer) _ent.worldObj).func_73046_m();
        if (_server != null) {
            _server.getCommandManager().executeCommand(_ent instanceof EntityPlayer ? (EntityPlayer) _ent : _server, ${input$command});
        }
    }
}
