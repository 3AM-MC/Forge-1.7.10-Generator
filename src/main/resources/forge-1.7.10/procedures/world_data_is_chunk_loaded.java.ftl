<#-- Checks whether the chunk containing the given block position is loaded. -->
(world.getChunkProvider() != null && world.getChunkProvider().chunkExists(((int) (${input$x})) >> 4, ((int) (${input$z})) >> 4))
