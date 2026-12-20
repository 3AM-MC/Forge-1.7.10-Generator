<#-- @formatter:off -->
<#--
  Forge 1.7.10 overlay registration.

  The common init() loads a @SideOnly(Side.CLIENT) helper reflectively on the
  client only; the helper registers one RenderGameOverlayEvent listener
  instance per overlay element on the Forge event bus.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;

public class ${JavaModName}Overlays {

	private ${JavaModName}Overlays() {
	}

	public static void init() {
		if (FMLCommonHandler.instance().getSide().isClient()) {
			try {
				Class.forName("${package}.init.${JavaModName}Overlays$Client").getMethod("init").invoke(null);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	@SideOnly(Side.CLIENT)
	public static class Client {

		public static void init() {
			<#list (types.overlays![]) as overlay>
			net.minecraftforge.common.MinecraftForge.EVENT_BUS.register(new ${package}.client.screens.${overlay.getModElement().getName()}Overlay());
			</#list>
		}
	}
}
<#-- @formatter:on -->
