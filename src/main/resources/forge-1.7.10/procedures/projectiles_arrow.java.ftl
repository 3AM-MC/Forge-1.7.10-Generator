<#-- Creates an arrow entity. Forge 1.7.10 has no piercing arrows; piercing is ignored. -->
<#include "proc_ent_b_macros.ftl">
<#assign _projClass = procEntBProjectileClass(generator.map(field$projectile, "projectiles"), field$projectile, "net.minecraft.entity.projectile.EntityArrow")>
/*@Entity*/(new Object() {
	public Entity create(World level, Entity shooter) {
		try {
			net.minecraft.entity.projectile.EntityArrow _arrow = new ${_projClass}(level);
			_arrow.shootingEntity = shooter;
			_arrow.setDamage(${input$damage});
			_arrow.setKnockbackStrength(${opt.toInt(input$knockback)});
			_arrow.canBePickedUp = <#if field$pickup == "ALLOWED">1<#elseif field$pickup == "CREATIVE_ONLY">2<#else>0</#if>;
<#if field$fire == "TRUE">
			_arrow.setFire(100);
</#if>
<#if field$particles == "TRUE">
			_arrow.setIsCritical(true);
</#if>
			return _arrow;
		} catch (Exception _ex) {
			return null;
		}
	}
}.create(projectileLevel, ${input$shooter}))
