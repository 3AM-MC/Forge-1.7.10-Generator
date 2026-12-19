/*@int*/(new Object() {
	public int get(World w, String name, Entity e) {
		try {
			net.minecraft.scoreboard.ScoreObjective _obj = w.getScoreboard().getObjective(name);
			if (_obj == null || e == null) {
				return 0;
			}
			return w.getScoreboard().getValueFromObjective(e.getCommandSenderName(), _obj).getScorePoints();
		} catch (Exception _ex) {
			return 0;
		}
	}
}.get(world, ${input$score}, ${input$entity}))