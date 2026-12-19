/*@Entity*/(new Object() {
	public Entity getRoot(Entity e) {
		Entity _r = e;
		while (_r.ridingEntity != null) {
			_r = _r.ridingEntity;
		}
		return _r;
	}
}.getRoot(${input$entity}))