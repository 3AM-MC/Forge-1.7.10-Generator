if (!world.isRemote) {
    world.createExplosion(null, ${input$x}, ${input$y}, ${input$z}, (float) (${input$power}), ${(field$mode != "NONE")?c});
}
