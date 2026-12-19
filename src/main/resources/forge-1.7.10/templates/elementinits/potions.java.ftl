<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom potion registration.

  Every potion element gets a Potion subclass (which registers itself in
  Potion.potionTypes from its constructor) and a matching drinkable
  ItemPotion subclass registered as a regular item. init() is called from mod
  pre-init and forces class initialisation.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.item.Item;
import net.minecraft.potion.Potion;

public class ${JavaModName}Potions {

	<#list (types.potions![]) as potion>
	public static final Potion ${potion.getModElement().getRegistryNameUpper()} = new ${package}.potion.${potion.getModElement().getName()}Potion(nextFreePotionId());
	public static final Item ${potion.getModElement().getRegistryNameUpper()}_ITEM = new ${package}.potion.${potion.getModElement().getName()}PotionItem();
	</#list>

	private ${JavaModName}Potions() {
	}

	/** Returns the highest unused potion id from Potion.potionTypes. */
	public static int nextFreePotionId() {
		for (int id = Potion.potionTypes.length - 1; id >= 0; id--) {
			if (Potion.potionTypes[id] == null) {
				return id;
			}
		}
		throw new IllegalStateException("No free potion id is available in Potion.potionTypes");
	}

	public static void init() {
		<#list (types.potions![]) as potion>
		GameRegistry.registerItem(${potion.getModElement().getRegistryNameUpper()}_ITEM, "${potion.getModElement().getRegistryName()}");
		</#list>
	}
}
<#-- @formatter:on -->
