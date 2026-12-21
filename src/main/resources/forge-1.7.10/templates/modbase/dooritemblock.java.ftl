package ${package}.item;

import net.minecraft.block.Block;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.ItemBlock;
import net.minecraft.item.ItemDoor;
import net.minecraft.item.ItemStack;
import net.minecraft.util.MathHelper;
import net.minecraft.world.World;

/**
 * Item form for generated door blocks. In 1.7.10 a plain ItemBlock only places
 * the lower cube; doors need both halves and a facing computed from the player.
 */
public class DoorItemBlock extends ItemBlock {

    public DoorItemBlock(Block block) {
        super(block);
        setMaxStackSize(1);
    }

    @Override
    public boolean onItemUse(ItemStack stack, EntityPlayer player, World world, int x, int y, int z, int side, float hitX, float hitY, float hitZ) {
        if (side != 1 || stack.stackSize == 0) {
            return false;
        }
        int lowerY = y + 1;
        if (!player.canPlayerEdit(x, lowerY, z, side, stack) || !player.canPlayerEdit(x, lowerY + 1, z, side, stack)) {
            return false;
        }
        Block block = this.field_150939_a;
        if (!block.canPlaceBlockAt(world, x, lowerY, z)) {
            return false;
        }
        int direction = MathHelper.floor_double((double) ((player.rotationYaw + 180.0F) * 4.0F / 360.0F) - 0.5D) & 3;
        ItemDoor.placeDoorBlock(world, x, lowerY, z, direction, block);
        --stack.stackSize;
        return true;
    }
}
