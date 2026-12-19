<#-- Creates a throwable projectile entity. Forge 1.7.10 has no llama spit; EntitySnowball is used instead. -->
<#include "proc_ent_b_macros.ftl">
<#assign _projClass = procEntBProjectileClass(generator.map(field$projectile, "projectiles"), field$projectile, "net.minecraft.entity.projectile.EntitySnowball")>
/*@Entity*/(new Object() {
	public Entity create(World level, Entity shooter) {
		try {
			if (shooter instanceof EntityLivingBase) {
				return (Entity) ${_projClass}.class.getConstructor(World.class, EntityLivingBase.class).newInstance(level, (EntityLivingBase) shooter);
			}
			return (Entity) ${_projClass}.class.getConstructor(World.class).newInstance(level);
		} catch (Exception _ex) {
			return null;
		}
	}
}.create(projectileLevel, ${input$shooter}))
