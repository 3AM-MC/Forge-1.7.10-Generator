<#-- Spawns an entity of the selected type at the given position and returns it. Lightning bolts are handled separately. -->
<#include "proc_world_entities.ftl">
<#assign _entityName = generator.map(field$entity, "entities")!"EntityZombie">
<#if _entityName == "0" || !_entityName?has_content><#assign _entityName = "EntityZombie"></#if>
<#assign _entityClass = procWorldEntityClass(_entityName)>
/*@Entity*/(new Object() {
	public Entity spawn(World w, double x, double y, double z) {
		if (w == null || w.isRemote) {
			return null;
		}
		try {
			Entity _spawned;
			if ("${_entityClass}" == "net.minecraft.entity.effect.EntityLightningBolt") {
				_spawned = new net.minecraft.entity.effect.EntityLightningBolt(w, x, y, z);
			} else {
				_spawned = (Entity) ${_entityClass}.class.getConstructor(World.class).newInstance(w);
			}
			_spawned.setLocationAndAngles(x, y, z, w.rand.nextFloat() * 360.0F, 0.0F);
			if (_spawned instanceof EntityLiving) {
				((EntityLiving) _spawned).onSpawnWithEgg(null);
			}
			w.spawnEntityInWorld(_spawned);
			return _spawned;
		} catch (Exception _ex) {
			return null;
		}
	}
}.spawn(world, ${input$x}, ${input$y}, ${input$z}))
