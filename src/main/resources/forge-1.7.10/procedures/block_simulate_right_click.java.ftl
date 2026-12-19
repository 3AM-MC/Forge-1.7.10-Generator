if (${input$entity} instanceof EntityPlayer) {
    EntityPlayer _player = (EntityPlayer) ${input$entity};
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    _player.worldObj.getBlock(_x, _y, _z).onBlockActivated(_player.worldObj, _x, _y, _z, _player, ForgeDirection.UP.ordinal(), 0.5F, 0.5F, 0.5F);
}
