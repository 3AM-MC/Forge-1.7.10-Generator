<#assign particleRaw = field$particle?string>
<#if particleRaw?starts_with("CUSTOM:")>
<#assign customParticleName = particleRaw?keep_after("CUSTOM:")>
if (world.isRemote) {
    ${package}.init.${JavaModName}Particles.spawnCustomParticle("${customParticleName}", world, ${input$x}, ${input$y}, ${input$z}, ${input$xs}, ${input$ys}, ${input$zs});
}
<#else>
<#assign particleName = generator.map(field$particle, "particles")!"smoke">
world.spawnParticle("${particleName}", ${input$x}, ${input$y}, ${input$z}, ${input$xs}, ${input$ys}, ${input$zs});
</#if>
