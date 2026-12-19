<#-- Returns the registered name of the team the entity's command sender name is in, or an empty string. -->
(new Object() {
	public String get(Entity _entity) {
		if (_entity == null || _entity.worldObj == null) {
			return "";
		}
		net.minecraft.scoreboard.ScorePlayerTeam _team = _entity.worldObj.getScoreboard().getPlayersTeam(_entity.getCommandSenderName());
		return _team == null ? "" : _team.getRegisteredName();
	}
}.get(${input$entity}))
