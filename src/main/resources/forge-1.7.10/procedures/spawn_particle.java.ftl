<#assign particleName = generator.map(field$particle, "particles")!"smoke">
world.spawnParticle("${particleName}", ${input$x}, ${input$y}, ${input$z}, ${input$xs}, ${input$ys}, ${input$zs});
