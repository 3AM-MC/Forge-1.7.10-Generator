<#-- @formatter:off -->
/*
 * The code of this mod element is always locked.
 *
 * You can register new events in this class too.
 *
 * Instances of this class are created and registered on both the Forge event
 * bus (MinecraftForge.EVENT_BUS) and the FML event bus
 * (FMLCommonHandler.instance().bus()) by ${JavaModName}CustomCode.load(),
 * which is called during mod pre-init. Add instance methods annotated with
 * @SubscribeEvent to listen to events, for example:
 *
 *   @SubscribeEvent
 *   public void onWorldLoad(net.minecraftforge.event.world.WorldEvent.Load event) {
 *
 *   }
 *
 *   @SubscribeEvent
 *   public void onPlayerTick(cpw.mods.fml.common.gameevent.TickEvent.PlayerTickEvent event) {
 *
 *   }
 *
 * If you want to make a plain independent class, create it using
 * Project Browser -> New... and make sure to make the class outside ${package}
 * as this package is managed by MCreator.
 *
 * If you change workspace package, modid or prefix, you will need
 * to manually adapt this file to these changes or remake it.
 *
 * This class will be added in the mod root package.
 */
package ${package};

import cpw.mods.fml.common.eventhandler.SubscribeEvent;

public class ${name} {

	public ${name}() {

	}

}
<#-- @formatter:on -->
