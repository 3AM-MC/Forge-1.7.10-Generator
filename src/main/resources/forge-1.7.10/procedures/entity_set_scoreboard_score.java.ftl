<#-- Sets a scoreboard score of the entity, creating the objective when it does not exist yet. -->
if (${input$entity} != null) {
	Entity _scoreEntity = ${input$entity};
	net.minecraft.scoreboard.Scoreboard _scoreBoard = _scoreEntity.worldObj.getScoreboard();
	net.minecraft.scoreboard.ScoreObjective _scoreObjective = _scoreBoard.getObjective(${input$score});
	if (_scoreObjective == null) {
		_scoreObjective = _scoreBoard.addScoreObjective(${input$score}, net.minecraft.scoreboard.IScoreObjectiveCriteria.field_96641_b);
	}
	_scoreBoard.func_96529_a(_scoreEntity.getCommandSenderName(), _scoreObjective).setScorePoints(${opt.toInt(input$value)});
}
