<#-- Shoots a projectile from a position in the given direction. -->
if (world != null && !world.isRemote) {
	Entity _entityToSpawn = ${input$projectile?replace("projectileLevel", "world")};
	if (_entityToSpawn != null) {
		_entityToSpawn.setPosition(${input$x}, ${input$y}, ${input$z});
		if (_entityToSpawn instanceof net.minecraft.entity.IProjectile) {
			((net.minecraft.entity.IProjectile) _entityToSpawn).setThrowableHeading(${input$dx}, ${input$dy}, ${input$dz}, ${opt.toFloat(input$speed)}, ${opt.toFloat(input$inaccuracy)});
		} else if (_entityToSpawn instanceof net.minecraft.entity.projectile.EntityFireball) {
			net.minecraft.entity.projectile.EntityFireball _shootFireball = (net.minecraft.entity.projectile.EntityFireball) _entityToSpawn;
			double _shootDirX = ${input$dx};
			double _shootDirY = ${input$dy};
			double _shootDirZ = ${input$dz};
			double _shootLength = Math.sqrt(_shootDirX * _shootDirX + _shootDirY * _shootDirY + _shootDirZ * _shootDirZ);
			if (_shootLength < 1.0E-4D) {
				_shootDirX = 1.0D;
				_shootDirY = 0.0D;
				_shootDirZ = 0.0D;
				_shootLength = 1.0D;
			}
			double _shootFactor = 0.1D * (double) (${input$speed});
			_shootFireball.accelerationX = _shootDirX / _shootLength * _shootFactor;
			_shootFireball.accelerationY = _shootDirY / _shootLength * _shootFactor;
			_shootFireball.accelerationZ = _shootDirZ / _shootLength * _shootFactor;
			_shootFireball.motionX = 0.0D;
			_shootFireball.motionY = 0.0D;
			_shootFireball.motionZ = 0.0D;
		}
		world.spawnEntityInWorld(_entityToSpawn);
	}
}
