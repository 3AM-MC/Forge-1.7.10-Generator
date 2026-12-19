if (${input$entity} instanceof EntityPlayer) {
    ((EntityPlayer) ${input$entity}).addChatMessage(new ChatComponentText(${input$text}));
}
