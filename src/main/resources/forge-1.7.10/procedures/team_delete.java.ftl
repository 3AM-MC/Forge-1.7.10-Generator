<#-- Removes the scoreboard team with the given name. -->
if (world != null && !world.isRemote) {
	net.minecraft.scoreboard.Scoreboard _teamBoard = world.getScoreboard();
	net.minecraft.scoreboard.ScorePlayerTeam _team = _teamBoard.getTeam(${input$name});
	if (_team != null) {
		_teamBoard.removeTeam(_team);
	}
}
