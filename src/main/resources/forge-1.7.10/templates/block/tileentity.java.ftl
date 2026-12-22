<#-- @formatter:off -->
<#--
  Forge 1.7.10 tile entity for blocks with an inventory.

  Implements IInventory so that the block inventory procedure blocks, hoppers,
  comparators and the container of a bound GUI can all use the same stack array.
  Contents are persisted to NBT with the vanilla "Items" list format.
-->
package ${package}.block.entity;

import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;

import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.inventory.IInventory;
import net.minecraft.item.ItemStack;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.nbt.NBTTagList;
import net.minecraft.tileentity.TileEntity;
import net.minecraft.util.StatCollector;

public class ${name}BlockEntity extends TileEntity implements IInventory {

	private final ItemStack[] inventory = new ItemStack[${data.inventorySize?c}];
	<#-- Arbitrary persistent block NBT lives beside the inventory. Procedures
	     commonly read a copy of writeToNBT, change one tag and apply it with
	     readFromNBT; without this store every custom key would be discarded. -->
	private NBTTagCompound extraData = new NBTTagCompound();
	private static final Set<String> RESERVED_NBT_KEYS = new HashSet<String>(Arrays.asList("id", "x", "y", "z", "Items"));

	@Override public int getSizeInventory() {
		return inventory.length;
	}

	@Override public ItemStack getStackInSlot(int index) {
		return index >= 0 && index < inventory.length ? inventory[index] : null;
	}

	@Override public ItemStack decrStackSize(int index, int count) {
		ItemStack stack = getStackInSlot(index);
		if (stack == null)
			return null;
		if (stack.stackSize <= count) {
			setInventorySlotContents(index, (ItemStack) null);
			return stack;
		}
		ItemStack result = stack.splitStack(count);
		markDirty();
		return result;
	}

	@Override public ItemStack getStackInSlotOnClosing(int index) {
		ItemStack stack = getStackInSlot(index);
		if (stack != null) {
			setInventorySlotContents(index, (ItemStack) null);
		}
		return stack;
	}

	@Override public void setInventorySlotContents(int index, ItemStack stack) {
		if (index < 0 || index >= inventory.length)
			return;
		if (stack != null && stack.stackSize > getInventoryStackLimit()) {
			stack.stackSize = getInventoryStackLimit();
		}
		inventory[index] = stack;
		markDirty();
	}

	@Override public int getInventoryStackLimit() {
		return ${data.inventoryStackSize?c};
	}

	@Override public boolean isUseableByPlayer(EntityPlayer player) {
		return worldObj != null && worldObj.getTileEntity(xCoord, yCoord, zCoord) == this
				&& player.getDistanceSq(xCoord + 0.5D, yCoord + 0.5D, zCoord + 0.5D) <= 64.0D;
	}

	@Override public void openInventory() {
	}

	@Override public void closeInventory() {
	}

	@Override public boolean isItemValidForSlot(int index, ItemStack stack) {
		return true;
	}

	@Override public String getInventoryName() {
		return StatCollector.translateToLocal("tile.${modid}.${registryname}.name");
	}

	@Override public boolean hasCustomInventoryName() {
		return false;
	}

	@Override public void writeToNBT(NBTTagCompound compound) {
		super.writeToNBT(compound);
		NBTTagList items = new NBTTagList();
		for (int i = 0; i < inventory.length; i++) {
			if (inventory[i] != null) {
				NBTTagCompound item = new NBTTagCompound();
				item.setByte("Slot", (byte) i);
				inventory[i].writeToNBT(item);
				items.appendTag(item);
			}
		}
		compound.setTag("Items", items);
		for (Object keyObject : extraData.func_150296_c()) {
			if (keyObject instanceof String) {
				String key = (String) keyObject;
				if (!RESERVED_NBT_KEYS.contains(key)) {
					compound.setTag(key, extraData.getTag(key));
				}
			}
		}
	}

	@Override public void readFromNBT(NBTTagCompound compound) {
		super.readFromNBT(compound);
		Arrays.fill(inventory, null);
		NBTTagList items = compound.getTagList("Items", 10);
		for (int i = 0; i < items.tagCount(); i++) {
			NBTTagCompound item = items.getCompoundTagAt(i);
			int slot = item.getByte("Slot") & 255;
			if (slot >= 0 && slot < inventory.length) {
				inventory[slot] = ItemStack.loadItemStackFromNBT(item);
			}
		}
		NBTTagCompound restored = new NBTTagCompound();
		for (Object keyObject : compound.func_150296_c()) {
			if (keyObject instanceof String) {
				String key = (String) keyObject;
				if (!RESERVED_NBT_KEYS.contains(key)) {
					restored.setTag(key, compound.getTag(key));
				}
			}
		}
		extraData = restored;
		markDirty();
	}

}
<#-- @formatter:on -->
