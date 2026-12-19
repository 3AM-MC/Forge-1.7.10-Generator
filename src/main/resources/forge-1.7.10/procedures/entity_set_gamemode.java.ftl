if (${input$entity} instanceof EntityPlayer) {
    ((EntityPlayer) ${input$entity}).setGameType(WorldSettings.GameType.${generator.map(field$gamemode, "gamemodes")});
}
