<#-- Adds an entity to a scoreboard team. Forge 1.7.10 teams store player names, so the entity's command sender name is used. -->
if (${input$entity} != null) {
	Entity _teamEntity = ${input$entity};
	if (_teamEntity.worldObj != null && !_teamEntity.worldObj.isRemote) {
		net.minecraft.scoreboard.Scoreboard _teamBoard = _teamEntity.worldObj.getScoreboard();
		net.minecraft.scoreboard.ScorePlayerTeam _team = _teamBoard.getTeam(${input$name});
		if (_team != null) {
			_teamBoard.func_151392_a(_teamEntity.getCommandSenderName(), _team.getRegisteredName());
		}
	}
}
