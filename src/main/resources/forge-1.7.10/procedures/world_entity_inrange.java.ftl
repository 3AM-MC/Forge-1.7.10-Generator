<#-- Nearest entity of the selected type within the given range around the position, or null when none exists. -->
<#include "proc_world_entities.ftl">
<#assign _entityClass = procWorldEntityClass(generator.map(field$entity, "entities"))>
/*@Entity*/(new Object() {
    public Entity find(World w, double x, double y, double z, double range) {
        if (range < 0) {
            return null;
        }
        java.util.List _list = w.getEntitiesWithinAABB(${_entityClass}.class, net.minecraft.util.AxisAlignedBB.getBoundingBox(x - range / 2.0D, y - range / 2.0D, z - range / 2.0D, x + range / 2.0D, y + range / 2.0D, z + range / 2.0D));
        Entity _nearest = null;
        double _best = Double.MAX_VALUE;
        for (Object _o : _list) {
            if (!(_o instanceof Entity)) {
                continue;
            }
            Entity _e = (Entity) _o;
            double _d = _e.getDistanceSq(x, y, z);
            if (_d < _best) {
                _best = _d;
                _nearest = _e;
            }
        }
        return _nearest;
    }
}.find(world, (double) (${input$x}), (double) (${input$y}), (double) (${input$z}), (double) (${input$range})))
