<#-- Forge 1.7.10 has no offhand slot; the main hand swing animation is played instead. -->
if (${input$entity} instanceof EntityLivingBase) {
	((EntityLivingBase) ${input$entity}).swingItem();
}
