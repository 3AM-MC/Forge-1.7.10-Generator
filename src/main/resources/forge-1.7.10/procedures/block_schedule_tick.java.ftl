{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    world.scheduleBlockUpdate(_x, _y, _z, world.getBlock(_x, _y, _z), ${opt.toInt(input$ticks)});
}
