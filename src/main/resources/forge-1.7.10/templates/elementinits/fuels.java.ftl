<#-- @formatter:off -->
<#--
  Forge 1.7.10 item fuel extension.

  Implements cpw.mods.fml.common.IFuelHandler and is registered with
  GameRegistry.registerFuelHandler in init(). The burn time is fuelPower (a
  fixed number or a procedure); fuelSuccessCondition can veto the custom burn
  time, in which case the handler returns 0 and vanilla/default handling
  continues. The procedure sees the "itemstack" variable (the burnt stack).
-->
<#include "/mcitems.ftl">
<#include "/procedures.java.ftl">
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.IFuelHandler;
import cpw.mods.fml.common.registry.GameRegistry;
import ${package}.procedures.*;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;

public class ${JavaModName}Fuels implements IFuelHandler {

	private ${JavaModName}Fuels() {
	}

	public static void init() {
		GameRegistry.registerFuelHandler(new ${JavaModName}Fuels());
	}

	@Override
	public int getBurnTime(ItemStack fuel) {
		if (fuel == null || fuel.getItem() == null) {
			return 0;
		}
		Item item = fuel.getItem();
		<#list (types.itemextensions![]) as extension>
		<#if extension.enableFuel>
		if (item == ${mappedMCItemToItem(extension.item)}) {
			ItemStack itemstack = fuel;
			<#if hasProcedure(extension.fuelSuccessCondition)>
			if (<@procedureOBJToConditionCode extension.fuelSuccessCondition/>) {
				return Math.max(0, (int) <#if hasProcedure(extension.fuelPower)><@procedureOBJToNumberCode extension.fuelPower/><#else>${(extension.fuelPower.getFixedValue())!0}</#if>);
			}
			<#else>
			return Math.max(0, (int) <#if hasProcedure(extension.fuelPower)><@procedureOBJToNumberCode extension.fuelPower/><#else>${(extension.fuelPower.getFixedValue())!0}</#if>);
			</#if>
		}
		</#if>
		</#list>
		return 0;
	}
}
<#-- @formatter:on -->
