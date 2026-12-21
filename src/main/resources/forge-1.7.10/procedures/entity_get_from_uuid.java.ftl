/*@Entity*/(new Object() {
	public Entity find(World w, String id) {
		try {
			java.util.UUID uuid = java.util.UUID.fromString(id);
			for (Object element : w.playerEntities) {
				if (element instanceof EntityPlayer) {
					EntityPlayer player = (EntityPlayer) element;
					if (uuid.equals(player.getUniqueID()))
						return player;
				}
			}
		} catch (Exception _e) {
		}
		return null;
	}
}.find(world, ${input$uuid}))
