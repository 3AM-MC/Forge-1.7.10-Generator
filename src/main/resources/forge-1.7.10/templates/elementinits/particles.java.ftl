<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom particle registration.

  The common init() loads a @SideOnly(Side.CLIENT) helper reflectively on the
  client only. Custom particles bind their own textures from
  textures/particle/<registry>.png, so no atlas sprite registration is needed.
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
	 * Spawns one of this mod's custom particles on the client. The actual
	 * Minecraft client classes live in the client-only nested class, so this
	 * method is safe to reference from common procedure code on a server.
	 */
	public static void spawnCustomParticle(String name, net.minecraft.world.World world, double x, double y, double z, double vx, double vy, double vz) {
		if (FMLCommonHandler.instance().getSide().isClient()) {
			try {
				Class.forName("${package}.init.${JavaModName}Particles$Client")
						.getMethod("spawn", String.class, net.minecraft.world.World.class, double.class, double.class, double.class, double.class, double.class, double.class)
						.invoke(null, name, world, x, y, z, vx, vy, vz);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	/**
	 * Client-only particle factory. To spawn a custom particle on the client use
	 * Minecraft.getMinecraft().effectRenderer.addEffect(new ${'$'}{package}.client.particle.&lt;Name&gt;Particle(world, x, y, z, vx, vy, vz)).
	 */
	@SideOnly(Side.CLIENT)
	public static class Client {

		public static void init() {
		}

		public static void spawn(String name, net.minecraft.world.World world, double x, double y, double z, double vx, double vy, double vz) {
			<#list (types.particles![]) as particle>
			if ("${particle.getModElement().getName()}".equals(name)) {
				net.minecraft.client.Minecraft.getMinecraft().effectRenderer.addEffect(new ${package}.client.particle.${particle.getModElement().getName()}Particle(world, x, y, z, vx, vy, vz));
				return;
			}
			</#list>
		}

	}
}
<#-- @formatter:on -->
