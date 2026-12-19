<#-- Returns how many blocks of the entity's bounding box are inside liquid. -->
/*@double*/(new Object() {
	public double get(Entity _entity) {
		if (_entity == null || _entity.worldObj == null || _entity.boundingBox == null) {
			return 0.0D;
		}
		double _height = 0.0D;
		int _minX = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.minX);
		int _maxX = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.maxX - 1.0E-4D);
		int _minZ = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.minZ);
		int _maxZ = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.maxZ - 1.0E-4D);
		int _minY = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.minY);
		int _maxY = net.minecraft.util.MathHelper.floor_double(_entity.boundingBox.maxY - 1.0E-4D);
		for (int _by = _minY; _by <= _maxY; _by++) {
			double _overlap = Math.min(_entity.boundingBox.maxY, _by + 1) - Math.max(_entity.boundingBox.minY, _by);
			if (_overlap <= 0.0D) {
				continue;
			}
			boolean _liquid = false;
			for (int _bx = _minX; _bx <= _maxX && !_liquid; _bx++) {
				for (int _bz = _minZ; _bz <= _maxZ; _bz++) {
					if (_entity.worldObj.getBlock(_bx, _by, _bz).getMaterial().isLiquid()) {
						_liquid = true;
						break;
					}
				}
			}
			if (_liquid) {
				_height += _overlap;
			}
		}
		return _height;
	}
}.get(${input$entity}))
