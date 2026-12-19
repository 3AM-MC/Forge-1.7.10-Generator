<#-- Plays a sound at the given position. Forge 1.7.10 has no sound categories, so the category is ignored. -->
<#assign _soundName = generator.map(field$sound, "sounds")?replace("CUSTOM:", "${modid}:")>
<#if _soundName?has_content>
if (world != null) {
	if (world.isRemote) {
		world.playSound(${input$x}, ${input$y}, ${input$z}, "${_soundName}", (float) (${input$level}), (float) (${input$pitch}), false);
	} else {
		world.playSoundEffect(${input$x}, ${input$y}, ${input$z}, "${_soundName}", (float) (${input$level}), (float) (${input$pitch}));
	}
}
</#if>
