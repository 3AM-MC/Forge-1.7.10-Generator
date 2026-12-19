<#-- Creates a new scoreboard team with the given name when it does not exist yet. -->
if (world != null && !world.isRemote) {
	net.minecraft.scoreboard.Scoreboard _teamBoard = world.getScoreboard();
	if (_teamBoard.getTeam(${input$name}) == null) {
		_teamBoard.createTeam(${input$name});
	}
}
