if (${input$entity} instanceof EntityPlayer) {
	((EntityPlayer) ${input$entity}).capabilities.disableDamage = ${input$condition};
	if (${input$entity} instanceof EntityPlayerMP) {
		((EntityPlayerMP) ${input$entity}).sendPlayerAbilities();
	}
}