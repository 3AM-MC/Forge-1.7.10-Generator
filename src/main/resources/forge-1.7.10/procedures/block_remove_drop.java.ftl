{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    Block _block = world.getBlock(_x, _y, _z);
    int _meta = world.getBlockMetadata(_x, _y, _z);
    _block.dropBlockAsItem(world, (int) (${input$x2}), (int) (${input$y2}), (int) (${input$z2}), _meta, 0);
    world.setBlockToAir(_x, _y, _z);
}
