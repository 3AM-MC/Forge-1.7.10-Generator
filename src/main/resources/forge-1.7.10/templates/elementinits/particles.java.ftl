<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom particle registration.

  The common init() loads a @SideOnly(Side.CLIENT) helper reflectively on the
  client only. The helper registers one TextureStitchEvent.Pre listener which
  adds the particle sprites to the block atlas (layer 1 of the particle
  renderer uses the block atlas).
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;

public class ${JavaModName}Particles {

	private ${JavaModName}Particles() {
	}

	public static void init() {
		if (FMLCommonHandler.instance().getSide().isClient()) {
			try {
				Class.forName("${package}.init.${JavaModName}Particles$Client").getMethod("init").invoke(null);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	/**
	 * Registers the particle sprites on the block texture atlas. To spawn a
	 * custom particle on the client use
	 * Minecraft.getMinecraft().effectRenderer.addEffect(new ${'$'}{package}.client.particle.&lt;Name&gt;Particle(world, x, y, z, vx, vy, vz)).
	 */
	@SideOnly(Side.CLIENT)
	public static class Client {

		static void init() {
			net.minecraftforge.common.MinecraftForge.EVENT_BUS.register(new Client());
		}

		@cpw.mods.fml.common.eventhandler.SubscribeEvent
		public void onTextureStitch(net.minecraftforge.client.event.TextureStitchEvent.Pre event) {
			if (event.map != net.minecraft.client.Minecraft.getMinecraft().getTextureMapBlocks()) {
				return;
			}
			<#list (types.particles![]) as particle>
			${package}.client.particle.${particle.getModElement().getName()}Particle.registerIcons(event.map);
			</#list>
		}
	}
}
<#-- @formatter:on -->
