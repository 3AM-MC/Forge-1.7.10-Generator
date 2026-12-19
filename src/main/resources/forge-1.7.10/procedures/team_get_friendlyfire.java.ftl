<#-- Returns whether friendly fire is enabled for the team. -->
((world != null && world.getScoreboard().getTeam(${input$name}) != null) ? world.getScoreboard().getTeam(${input$name}).getAllowFriendlyFire() : false)
