<#-- Enables or disables friendly fire for the team. -->
if (world != null && !world.isRemote) {
	net.minecraft.scoreboard.ScorePlayerTeam _team = world.getScoreboard().getTeam(${input$name});
	if (_team != null) {
		_team.setAllowFriendlyFire(${input$condition});
	}
}
