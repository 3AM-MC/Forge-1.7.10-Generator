<#include "proc_world_entities.ftl">
<#assign _entityClass = procWorldEntityClass(generator.map(field$entity, "entities"))>
/*@Entity*/(new Object() {
	public Entity create(World w) {
		try {
			return ${_entityClass}.class.getConstructor(World.class).newInstance(w);
		} catch (Exception _e) {
			return null;
		}
	}
}.create(world))