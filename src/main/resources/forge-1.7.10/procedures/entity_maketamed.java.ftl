if (${input$entity} instanceof EntityTameable && ${input$sourceentity} instanceof EntityLivingBase) {
    ((EntityTameable) ${input$entity}).setTamed(true);
    ((EntityTameable) ${input$entity}).func_152115_b(((EntityLivingBase) ${input$sourceentity}).getUniqueID().toString());
}
