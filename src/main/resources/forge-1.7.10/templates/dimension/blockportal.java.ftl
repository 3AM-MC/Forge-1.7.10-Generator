<#-- @formatter:off -->
<#--
  Forge 1.7.10 portal block for a custom dimension.

  The generated portal is frameless: the portal igniter creates the 2 x 3
  portal blocks directly, so the vanilla neighbour check (which would delete
  any BlockPortal without a complete obsidian frame) is disabled. Walking into
  the portal sends the entity to the linked custom dimension, and walking into
  a portal of the custom dimension sends it back to the overworld. Players are
  moved by ServerConfigurationManager.transferPlayerToDimension, non-player
  entities by a copy of the vanilla Entity.travelToDimension lifecycle that
  passes the generated safe-landing teleporter to the target world.

  block metadata: 1 = portal plane spans the X axis, 2 = portal plane spans
  the Z axis (same convention as net.minecraft.block.BlockPortal).
-->
<#assign portalLight = ((data.portalLuminance!0) / 15.0)?c>
package ${package}.block;

import net.minecraft.block.Block;
import net.minecraft.block.BlockPortal;
import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityList;
import net.minecraft.entity.item.EntityMinecartContainer;
import net.minecraft.entity.player.EntityPlayerMP;
import net.minecraft.item.ItemStack;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.nbt.NBTTagList;
import net.minecraft.server.MinecraftServer;
import net.minecraft.world.World;
import net.minecraft.world.WorldServer;
import ${package}.init.${JavaModName}Dimensions;
import ${package}.world.dimension.${name}Teleporter;

public class ${name}PortalBlock extends BlockPortal {

    public ${name}PortalBlock() {
        super();
        this.setHardness(-1.0F);
        this.setStepSound(soundTypeGlass);
        this.setBlockName("${modid}.${registryname}_portal");
        this.setLightLevel(${portalLight}F);
    }

    @Override
    public void onNeighborBlockChange(World world, int x, int y, int z, Block neighbor) {
        // The generated portal has no obsidian frame to validate.
    }

    /**
     * Builds a 2 x 3 portal whose bottom-left block is (x, y, z).
     * When alongX is true the portal spans the X axis, otherwise the Z axis.
     * Returns false (and changes nothing) if any of the six blocks is occupied.
     */
    public boolean portalSpawn(World world, int x, int y, int z, boolean alongX) {
        if (world.isRemote) {
            return false;
        }
        for (int width = 0; width < 2; width++) {
            for (int height = 0; height < 3; height++) {
                int bx = alongX ? x + width : x;
                int bz = alongX ? z : z + width;
                int by = y + height;
                if (by < 1 || by > 254) {
                    return false;
                }
                if (!world.isAirBlock(bx, by, bz) && !world.getBlock(bx, by, bz).isReplaceable(world, bx, by, bz)) {
                    return false;
                }
            }
        }
        int metadata = alongX ? 1 : 2;
        for (int width = 0; width < 2; width++) {
            for (int height = 0; height < 3; height++) {
                int bx = alongX ? x + width : x;
                int bz = alongX ? z : z + width;
                world.setBlock(bx, y + height, bz, this, metadata, 3);
            }
        }
        return true;
    }

    @Override
    public void onEntityCollidedWithBlock(World world, int x, int y, int z, Entity entity) {
        if (world.isRemote || entity == null) {
            return;
        }
        if (entity.ridingEntity != null || entity.riddenByEntity != null) {
            return;
        }
        if (entity.timeUntilPortal > 0) {
            return;
        }
        int targetDimension = entity.dimension == ${JavaModName}Dimensions.${registryname?upper_case} ? 0 : ${JavaModName}Dimensions.${registryname?upper_case};
        entity.timeUntilPortal = entity.getPortalCooldown();

        if (entity instanceof EntityPlayerMP) {
            EntityPlayerMP player = (EntityPlayerMP) entity;
            MinecraftServer server = MinecraftServer.getServer();
            WorldServer targetWorld = server.worldServerForDimension(targetDimension);
            server.getConfigurationManager().transferPlayerToDimension(player, targetDimension,
                    new ${name}Teleporter(targetWorld));
        } else {
            this.transferNonPlayer(entity, targetDimension);
        }
    }

    /**
     * Moves a non-player entity to another dimension through the generated
     * teleporter. Entity.travelToDimension cannot take a Teleporter argument,
     * so its 1.7.10 lifecycle is reproduced here: set the new dimension, remove
     * the old entity, let the five argument transferEntityToWorld overload
     * place it with the custom teleporter, reload a copy from NBT in the target
     * world, mark the original as dead and reset both worlds' entity ticks.
     * Inventory-carrying carts are snapshotted before removal so their cargo
     * survives and is not spilled into the source world.
     */
    private void transferNonPlayer(Entity entity, int targetDimension) {
        if (entity.worldObj.isRemote || entity.isDead) {
            return;
        }
        MinecraftServer server = MinecraftServer.getServer();
        int oldDimension = entity.dimension;
        WorldServer oldWorld = server.worldServerForDimension(oldDimension);
        WorldServer targetWorld = server.worldServerForDimension(targetDimension);
        // Snapshot the persisted entity data before removal.
        // EntityMinecartContainer.setDead() drops its cargo while removeEntity()
        // runs, so the inventory has to be saved here.
        NBTTagCompound snapshot = new NBTTagCompound();
        entity.writeToNBT(snapshot);
        if (entity instanceof EntityMinecartContainer) {
            // Empty the source cart before removeEntity() so setDead() cannot
            // spawn its cargo as item entities in the source world. The saved
            // Items tag is restored on the transferred cart below.
            EntityMinecartContainer sourceCart = (EntityMinecartContainer) entity;
            for (int slot = 0; slot < sourceCart.getSizeInventory(); slot++) {
                sourceCart.setInventorySlotContents(slot, null);
            }
        }
        entity.dimension = targetDimension;
        entity.worldObj.removeEntity(entity);
        entity.isDead = false;
        server.getConfigurationManager().transferEntityToWorld(entity, oldDimension, oldWorld, targetWorld,
                new ${name}Teleporter(targetWorld));
        Entity transferred = EntityList.createEntityByName(EntityList.getEntityString(entity), targetWorld);
        if (transferred != null) {
            transferred.copyDataFrom(entity, true);
            if (transferred instanceof EntityMinecartContainer && snapshot.hasKey("Items", 9)) {
                // copyDataFrom() saw the emptied source inventory, so restore
                // the slots saved in the snapshot (chest and hopper carts).
                EntityMinecartContainer transferredCart = (EntityMinecartContainer) transferred;
                NBTTagList items = snapshot.getTagList("Items", 10);
                for (int i = 0; i < items.tagCount(); i++) {
                    NBTTagCompound itemTag = items.getCompoundTagAt(i);
                    int slot = itemTag.getByte("Slot") & 255;
                    if (slot < transferredCart.getSizeInventory()) {
                        transferredCart.setInventorySlotContents(slot, ItemStack.loadItemStackFromNBT(itemTag));
                    }
                }
            }
            targetWorld.spawnEntityInWorld(transferred);
        }
        entity.isDead = true;
        oldWorld.resetUpdateEntityTick();
        targetWorld.resetUpdateEntityTick();
        // EntityItem's post-super merge runs on the dead original and
        // combineItems() rejects dead callers. Other subclass extras, such as
        // the display block of a minecart, are carried by copyDataFrom().
    }
}
<#-- @formatter:on -->
