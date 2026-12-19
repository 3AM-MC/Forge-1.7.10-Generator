<#-- Checks whether at least one entity of the selected type is within the given range around the position. -->
<#include "proc_world_entities.ftl">
<#assign _entityClass = procWorldEntityClass(generator.map(field$entity, "entities"))>
(new Object() {
    public boolean exists(World w, double x, double y, double z, double range) {
        if (range < 0) {
            return false;
        }
        return !w.getEntitiesWithinAABB(${_entityClass}.class, net.minecraft.util.AxisAlignedBB.getBoundingBox(x - range / 2.0D, y - range / 2.0D, z - range / 2.0D, x + range / 2.0D, y + range / 2.0D, z + range / 2.0D)).isEmpty();
    }
}.exists(world, (double) (${input$x}), (double) (${input$y}), (double) (${input$z}), (double) (${input$range})))
