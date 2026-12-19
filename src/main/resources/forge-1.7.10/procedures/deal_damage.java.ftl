if (${input$entity} instanceof EntityLivingBase && ${input$damagesource} != null) {
    ((EntityLivingBase) ${input$entity}).attackEntityFrom(${input$damagesource}, (float) (${input$amount}));
}
