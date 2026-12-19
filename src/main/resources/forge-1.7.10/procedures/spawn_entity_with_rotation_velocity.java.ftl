<#-- Spawns an entity of the selected type with the given position, rotation and motion. -->
<#include "proc_world_entities.ftl">
<#assign _entityName = generator.map(field$entity, "entities")!"EntityZombie">
<#if _entityName == "0" || !_entityName?has_content><#assign _entityName = "EntityZombie"></#if>
<#assign _entityClass = procWorldEntityClass(_entityName)>
if (world != null && !world.isRemote) {
	try {
		Entity _spawned;
		if ("${_entityClass}" == "net.minecraft.entity.effect.EntityLightningBolt") {
			_spawned = new net.minecraft.entity.effect.EntityLightningBolt(world, ${input$x}, ${input$y}, ${input$z});
		} else {
			_spawned = (Entity) ${_entityClass}.class.getConstructor(World.class).newInstance(world);
		}
		_spawned.setLocationAndAngles(${input$x}, ${input$y}, ${input$z}, (float) (${input$yaw}), (float) (${input$pitch}));
		_spawned.motionX = ${input$vx};
		_spawned.motionY = ${input$vy};
		_spawned.motionZ = ${input$vz};
		if (_spawned instanceof EntityLivingBase) {
			EntityLivingBase _spawnedLiving = (EntityLivingBase) _spawned;
			_spawnedLiving.renderYawOffset = (float) (${input$yaw});
			_spawnedLiving.prevRenderYawOffset = (float) (${input$yaw});
			_spawnedLiving.rotationYawHead = (float) (${input$yaw});
			_spawnedLiving.prevRotationYawHead = (float) (${input$yaw});
			_spawnedLiving.rotationYaw = (float) (${input$yaw});
			_spawnedLiving.prevRotationYaw = (float) (${input$yaw});
		}
		if (_spawned instanceof EntityLiving) {
			((EntityLiving) _spawned).onSpawnWithEgg(null);
		}
		world.spawnEntityInWorld(_spawned);
	} catch (Exception _ex) {
	}
}
