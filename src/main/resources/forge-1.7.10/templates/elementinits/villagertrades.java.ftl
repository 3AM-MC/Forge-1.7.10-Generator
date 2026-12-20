<#-- @formatter:off -->
<#--
  Forge 1.7.10 villager trades.

  Each trade element becomes an IVillageTradeHandler registered for the
  selected profession id. MerchantRecipe is built from the three item stacks
  and its maxUses value is patched through the NBT round trip.
-->
<#include "/mcitems.ftl">
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import java.util.Random;
import cpw.mods.fml.common.registry.VillagerRegistry;
import net.minecraft.entity.passive.EntityVillager;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.village.MerchantRecipe;
import net.minecraft.village.MerchantRecipeList;

public class ${JavaModName}VillagerTrades {

	private ${JavaModName}VillagerTrades() {
	}

	private static MerchantRecipe makeTrade(ItemStack buy1, ItemStack buy2, ItemStack sell, int maxUses) {
		MerchantRecipe recipe = new MerchantRecipe(buy1, buy2, sell);
		NBTTagCompound tag = recipe.writeToTags();
		tag.setInteger("uses", 0);
		tag.setInteger("maxUses", maxUses);
		return new MerchantRecipe(tag);
	}

	public static void load() {
		<#list (types.villagertrades![]) as trade>
		<#if trade.villagerProfession??>
		<#assign profRaw = trade.villagerProfession.getUnmappedValue()!"">
		<#if profRaw?starts_with("CUSTOM:")>
		<#if (types.villagerprofessions![])?has_content>
		<#assign profName = profRaw?replace("CUSTOM:", "")>
		if (${JavaModName}VillagerProfessions.idOf("${profName}") >= 0) {
			VillagerRegistry.instance().registerVillageTradeHandler(${JavaModName}VillagerProfessions.idOf("${profName}"), new VillagerRegistry.IVillageTradeHandler() {
				@Override
				public void manipulateTradesForVillager(EntityVillager villager, MerchantRecipeList recipeList, Random random) {
					<#list (trade.trades![]) as entry>
					<#if entry.price1?? && !entry.price1.isEmpty() && entry.offer?? && !entry.offer.isEmpty()>
					recipeList.add(makeTrade(${mappedMCItemToItemStackCode(entry.price1, entry.countPrice1)}, <#if entry.price2?? && !entry.price2.isEmpty()>${mappedMCItemToItemStackCode(entry.price2, entry.countPrice2)}<#else>null</#if>, ${mappedMCItemToItemStackCode(entry.offer, entry.countOffer)}, ${entry.maxTrades?c}));
					</#if>
					</#list>
				}
			});
		}
		</#if>
		<#elseif profRaw != "WANDERINGTRADER" && profRaw != "NONE">
		VillagerRegistry.instance().registerVillageTradeHandler(${generator.map(profRaw, "villagerprofessions")}, new VillagerRegistry.IVillageTradeHandler() {
			@Override
			public void manipulateTradesForVillager(EntityVillager villager, MerchantRecipeList recipeList, Random random) {
				<#list (trade.trades![]) as entry>
				<#if entry.price1?? && !entry.price1.isEmpty() && entry.offer?? && !entry.offer.isEmpty()>
				recipeList.add(makeTrade(${mappedMCItemToItemStackCode(entry.price1, entry.countPrice1)}, <#if entry.price2?? && !entry.price2.isEmpty()>${mappedMCItemToItemStackCode(entry.price2, entry.countPrice2)}<#else>null</#if>, ${mappedMCItemToItemStackCode(entry.offer, entry.countOffer)}, ${entry.maxTrades?c}));
				</#if>
				</#list>
			}
		});
		</#if>
		</#if>
		</#list>
	}
}
<#-- @formatter:on -->
