<#-- Shoots a projectile from the entity's eyes in its looking direction. -->
if (${input$entity} != null) {
	Entity _shootFrom = ${input$entity};
	World projectileLevel = _shootFrom.worldObj;
	if (projectileLevel != null && !projectileLevel.isRemote) {
		Entity _entityToSpawn = ${input$projectile};
		if (_entityToSpawn != null) {
			if (_entityToSpawn instanceof net.minecraft.entity.projectile.EntityArrow) {
				((net.minecraft.entity.projectile.EntityArrow) _entityToSpawn).shootingEntity = _shootFrom;
			}
			_entityToSpawn.setPosition(_shootFrom.posX, _shootFrom.posY + (double) _shootFrom.getEyeHeight() - 0.1D, _shootFrom.posZ);
			Vec3 _shootDirection = _shootFrom.getLookVec();
			if (_entityToSpawn instanceof net.minecraft.entity.IProjectile) {
				((net.minecraft.entity.IProjectile) _entityToSpawn).setThrowableHeading(_shootDirection.xCoord, _shootDirection.yCoord, _shootDirection.zCoord, ${opt.toFloat(input$speed)}, ${opt.toFloat(input$inaccuracy)});
			} else if (_entityToSpawn instanceof net.minecraft.entity.projectile.EntityFireball) {
				net.minecraft.entity.projectile.EntityFireball _shootFireball = (net.minecraft.entity.projectile.EntityFireball) _entityToSpawn;
				double _shootLength = Math.sqrt(_shootDirection.xCoord * _shootDirection.xCoord + _shootDirection.yCoord * _shootDirection.yCoord + _shootDirection.zCoord * _shootDirection.zCoord);
				if (_shootLength < 1.0E-4D) {
					_shootLength = 1.0D;
				}
				double _shootFactor = 0.1D * (double) (${input$speed});
				_shootFireball.accelerationX = _shootDirection.xCoord / _shootLength * _shootFactor;
				_shootFireball.accelerationY = _shootDirection.yCoord / _shootLength * _shootFactor;
				_shootFireball.accelerationZ = _shootDirection.zCoord / _shootLength * _shootFactor;
				_shootFireball.motionX = 0.0D;
				_shootFireball.motionY = 0.0D;
				_shootFireball.motionZ = 0.0D;
				if (_shootFrom instanceof EntityLivingBase) {
					_shootFireball.shootingEntity = (EntityLivingBase) _shootFrom;
				}
			}
			projectileLevel.spawnEntityInWorld(_entityToSpawn);
		}
	}
}
