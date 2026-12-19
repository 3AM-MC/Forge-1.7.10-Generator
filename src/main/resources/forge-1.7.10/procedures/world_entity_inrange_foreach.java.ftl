<#-- Runs the action for every entity within the given range around the position, nearest first. -->
{
    final double _x = (double) (${input$x});
    final double _y = (double) (${input$y});
    final double _z = (double) (${input$z});
    final double _range = (double) (${input$range});
    java.util.List _found = new java.util.ArrayList(world.getEntitiesWithinAABB(Entity.class, net.minecraft.util.AxisAlignedBB.getBoundingBox(_x - _range / 2.0D, _y - _range / 2.0D, _z - _range / 2.0D, _x + _range / 2.0D, _y + _range / 2.0D, _z + _range / 2.0D)));
    java.util.Collections.sort(_found, new java.util.Comparator() {
        public int compare(Object _a, Object _b) {
            double _da = ((Entity) _a).getDistanceSq(_x, _y, _z);
            double _db = ((Entity) _b).getDistanceSq(_x, _y, _z);
            return _da < _db ? -1 : (_da > _db ? 1 : 0);
        }
    });
    for (Object _o : _found) {
        Entity entityiterator = (Entity) _o;
        ${statement$foreach}
    }
}
