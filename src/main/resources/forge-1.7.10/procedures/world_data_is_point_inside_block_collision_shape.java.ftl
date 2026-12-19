<#-- Checks whether the given world-space point lies inside the collision shape of the block containing it. -->
(new Object() {
    public boolean test(World w, Vec3 p) {
        if (p == null) {
            return false;
        }
        int _x = (int) Math.floor(p.xCoord);
        int _y = (int) Math.floor(p.yCoord);
        int _z = (int) Math.floor(p.zCoord);
        Block _b = w.getBlock(_x, _y, _z);
        net.minecraft.util.AxisAlignedBB _bb = _b.getCollisionBoundingBoxFromPool(w, _x, _y, _z);
        if (_bb == null) {
            return false;
        }
        return p.xCoord >= _bb.minX && p.xCoord <= _bb.maxX
            && p.yCoord >= _bb.minY && p.yCoord <= _bb.maxY
            && p.zCoord >= _bb.minZ && p.zCoord <= _bb.maxZ;
    }
}.test(world, ${input$point}))
