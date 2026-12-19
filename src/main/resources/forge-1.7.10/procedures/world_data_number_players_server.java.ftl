<#-- Number of players currently online on the server. -->
/*@int*/(MinecraftServer.getServer() != null ? MinecraftServer.getServer().getCurrentPlayerCount() : world.playerEntities.size())
