<#-- Creates a fireball entity. Forge 1.7.10 has no dragon fireball; EntityLargeFireball is used instead. -->
<#include "proc_ent_b_macros.ftl">
<#assign _projClass = procEntBProjectileClass(generator.map(field$projectile, "projectiles"), field$projectile, "net.minecraft.entity.projectile.EntityLargeFireball")>
/*@Entity*/(new Object() {
	public Entity create(World level, Entity shooter) {
		try {
			Entity _fireballEntity = new ${_projClass}(level);
			if (_fireballEntity instanceof net.minecraft.entity.projectile.EntityFireball) {
				net.minecraft.entity.projectile.EntityFireball _fireball = (net.minecraft.entity.projectile.EntityFireball) _fireballEntity;
				double _dirX = ${input$ax};
				double _dirY = ${input$ay};
				double _dirZ = ${input$az};
				if (_dirX == 0.0D && _dirY == 0.0D && _dirZ == 0.0D && shooter instanceof EntityLivingBase) {
					Vec3 _look = shooter.getLookVec();
					_dirX = _look.xCoord;
					_dirY = _look.yCoord;
					_dirZ = _look.zCoord;
				}
				double _len = Math.sqrt(_dirX * _dirX + _dirY * _dirY + _dirZ * _dirZ);
				if (_len < 1.0E-4D) {
					_dirX = 0.1D;
					_dirY = 0.0D;
					_dirZ = 0.0D;
					_len = 0.1D;
				}
				_fireball.accelerationX = _dirX / _len * 0.1D;
				_fireball.accelerationY = _dirY / _len * 0.1D;
				_fireball.accelerationZ = _dirZ / _len * 0.1D;
				_fireball.motionX = 0.0D;
				_fireball.motionY = 0.0D;
				_fireball.motionZ = 0.0D;
				if (shooter instanceof EntityLivingBase) {
					_fireball.shootingEntity = (EntityLivingBase) shooter;
				}
			}
			return _fireballEntity;
		} catch (Exception _ex) {
			return null;
		}
	}
}.create(projectileLevel, ${input$shooter}))
