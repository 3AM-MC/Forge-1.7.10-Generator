<#assign particleName = generator.map(field$particle, "particles")!"smoke">
if (world instanceof WorldServer) {
    ((WorldServer) world).func_147487_a("${particleName}", ${input$x}, ${input$y}, ${input$z}, (int) (${input$count}), ${input$dx}, ${input$dy}, ${input$dz}, ${input$speed});
}
