/*@Entity*/(new Object() {
	public Entity find(World w, String id) {
		try {
			return w.getPlayerEntityByUUID(java.util.UUID.fromString(id));
		} catch (Exception _e) {
			return null;
		}
	}
}.find(world, ${input$uuid}))