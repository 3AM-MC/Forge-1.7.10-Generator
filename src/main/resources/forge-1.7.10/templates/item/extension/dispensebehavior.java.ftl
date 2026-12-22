<#-- @formatter:off -->
<#--
  Forge 1.7.10 dispense behavior extension.

  BehaviorDefaultDispenseItem keeps the vanilla dispense sound and particles;
  dispenseStack() is the overridable hook that decides what happens to the
  stack. Registered by <JavaModName>ItemExtensions.load().
-->
<#include "/mcitems.ftl">
<#include "/procedures.java.ftl">
package ${package}.item.extension;

import ${package}.procedures.*;
import net.minecraft.block.BlockDispenser;
import net.minecraft.dispenser.BehaviorDefaultDispenseItem;
import net.minecraft.dispenser.IBlockSource;
import net.minecraft.dispenser.IPosition;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraft.world.World;
import net.minecraftforge.common.util.ForgeDirection;

public class ${name}ItemExtension {

	public static void init() {
		BlockDispenser.dispenseBehaviorRegistry.putObject(${mappedMCItemToItem(data.item)}, new BehaviorDefaultDispenseItem() {

			@Override
			protected ItemStack dispenseStack(IBlockSource source, ItemStack stack) {
				World world = source.getWorld();
				double x = source.getX();
				double y = source.getY();
				double z = source.getZ();
				ForgeDirection direction = ForgeDirection.getOrientation(source.getBlockMetadata());
				IPosition position = BlockDispenser.func_149939_a(source);
				ItemStack itemstack = stack;
				<#if hasProcedure(data.dispenseSuccessCondition)>
				boolean success = <@procedureOBJToConditionCode data.dispenseSuccessCondition/>;
				<#else>
				boolean success = true;
				</#if>
				<#if hasReturnValueOf(data.dispenseResultItemstack, "itemstack")>
				if (success) {
					ItemStack result = <@procedureOBJToItemstackCode data.dispenseResultItemstack/>;
					if (result != null && result.stackSize > 0) {
						return result;
					}
				}
				</#if>
				if (success) {
					stack.stackSize--;
				}
				return stack;
			}
		});
	}
}
<#-- @formatter:on -->
