if (${input$entity} instanceof EntityLivingBase) {
    ((EntityLivingBase) ${input$entity}).addPotionEffect(new PotionEffect(${generator.map(field$potion, "effects")}.id, (int) (${input$duration}), (int) (${input$level}), ${input$ambient}));
}
