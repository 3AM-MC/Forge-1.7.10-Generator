<#-- @formatter:off -->
<#--
  Forge 1.7.10 GUI handler.

  The client window is created through reflection so that a dedicated server
  never has to resolve the client-only GUI classes.
-->
package ${package}.init;

import java.lang.reflect.Constructor;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.world.World;
import cpw.mods.fml.common.network.IGuiHandler;

public class ${JavaModName}GuiHandler implements IGuiHandler {

	@Override public Object getServerGuiElement(int id, EntityPlayer player, World world, int x, int y, int z) {
		<#list (types.guis![]) as gui>
		if (id == ${JavaModName}GUIs.${gui.getModElement().getRegistryNameUpper()}_ID)
			return new ${package}.client.gui.${gui.getModElement().getName()}Gui.ContainerMod(player, world, x, y, z);
		</#list>

		return null;
	}

	@Override public Object getClientGuiElement(int id, EntityPlayer player, World world, int x, int y, int z) {
		try {
			<#list (types.guis![]) as gui>
			if (id == ${JavaModName}GUIs.${gui.getModElement().getRegistryNameUpper()}_ID) {
				Class<?> containerClass = Class.forName("${package}.client.gui.${gui.getModElement().getName()}Gui$ContainerMod");
				Class<?> windowClass = Class.forName("${package}.client.gui.${gui.getModElement().getName()}Gui$GuiWindow");
				Constructor<?> containerConstructor = containerClass.getConstructor(EntityPlayer.class, World.class, int.class, int.class, int.class);
				Object container = containerConstructor.newInstance(player, world, x, y, z);
				return windowClass.getConstructor(containerClass).newInstance(container);
			}
			</#list>
		} catch (Exception exception) {
			exception.printStackTrace();
		}

		return null;
	}

}
<#-- @formatter:on -->
