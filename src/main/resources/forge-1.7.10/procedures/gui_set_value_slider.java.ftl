<#-- Sets a slider in the server-side GUI state and syncs it to the client. -->
if (${input$entity} instanceof net.minecraft.entity.player.EntityPlayer)
    ${package}.init.${JavaModName}GUIs.State.setServerAndSync((net.minecraft.entity.player.EntityPlayer) ${input$entity}, "${field$slider}", 2, ${input$value});
