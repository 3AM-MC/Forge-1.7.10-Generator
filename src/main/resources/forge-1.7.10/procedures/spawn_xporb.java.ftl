if (!world.isRemote) {
    world.spawnEntityInWorld(new EntityXPOrb(world, ${input$x}, ${input$y}, ${input$z}, (int) (${input$xpamount})));
}
