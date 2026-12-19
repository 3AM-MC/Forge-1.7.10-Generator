if (!world.isRemote) {
    net.minecraft.util.IChatComponent _component = new ChatComponentText(${input$text});
    for (Object _playerObj : world.playerEntities) {
        if (_playerObj instanceof EntityPlayer) {
            ((EntityPlayer) _playerObj).addChatMessage(_component);
        }
    }
}
