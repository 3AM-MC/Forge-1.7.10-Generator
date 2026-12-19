<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom game rules.

  1.7.10 has no game rule registry: rules live in each world's GameRules map
  as string keys. This listener registers every custom rule with its default
  value when a world loads. A rule is only added when it is not present yet,
  so values saved in the world are preserved. init() is called from mod
  pre-init.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import net.minecraft.world.GameRules;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.event.world.WorldEvent;

public class ${JavaModName}GameRules {

	private ${JavaModName}GameRules() {
	}

	public static void init() {
		MinecraftForge.EVENT_BUS.register(new ${JavaModName}GameRules());
	}

	@SubscribeEvent
	public void onWorldLoad(WorldEvent.Load event) {
		if (event.world == null) {
			return;
		}
		GameRules rules = event.world.getGameRules();
		if (rules == null) {
			return;
		}
		<#list (types.gamerules![]) as gamerule>
		if (!rules.hasRule("${gamerule.getModElement().getRegistryName()}")) {
			rules.addGameRule("${gamerule.getModElement().getRegistryName()}", "<#if gamerule.type == "Number">${gamerule.defaultValueNumber?c}<#else>${gamerule.defaultValueLogic?c}</#if>");
		}
		</#list>
	}
}
<#-- @formatter:on -->
