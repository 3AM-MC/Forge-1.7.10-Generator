<#-- @formatter:off -->
<#--
  Forge 1.7.10 key bindings.

  The common class only exposes init(); the key codes and the FML input
  listener live in a @SideOnly(Side.CLIENT) nested class that is loaded
  reflectively on the client side only.

  Forge 1.7.10 stores key bindings in an IntHashMap keyed only by the key
  code. Registering another KeyBinding for a key that is already used by the
  game (for example W) replaces the vanilla entry, so the vanilla binding no
  longer receives pressed/released state. To keep movement and other vanilla
  controls working, key triggers are matched against the raw keyboard event
  instead of creating competing KeyBinding objects.
-->
<#include "/procedures.java.ftl">
<#function keyCategory raw>
    <#if raw == "movement"><#return "key.categories.movement">
    <#elseif raw == "multiplayer"><#return "key.categories.multiplayer">
    <#elseif raw == "gameplay"><#return "key.categories.gameplay">
    <#elseif raw == "inventory"><#return "key.categories.inventory">
    <#elseif raw == "creative"><#return "key.categories.creative">
    <#elseif raw == "misc" || raw == "spectator"><#return "key.categories.misc">
    <#else><#return raw>
    </#if>
</#function>
<#function triggerCode keybind>
    <#return generator.map(keybind.triggerKey.getUnmappedValue(), "keybuttons")>
</#function>
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import ${package}.procedures.*;

public class ${JavaModName}KeyMappings {

	private ${JavaModName}KeyMappings() {
	}

	public static void init() {
		if (FMLCommonHandler.instance().getSide().isClient()) {
			try {
				Class.forName("${package}.init.${JavaModName}KeyMappings$Client").getMethod("init").invoke(null);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	@SideOnly(Side.CLIENT)
	public static class Client {

		<#list (types.keybinds![]) as keybind>
		<#assign raw = keybind.triggerKey.getUnmappedValue()>
		<#if !raw?starts_with("MOUSE")>
		public static final int KEY_${keybind.getModElement().getRegistryNameUpper()} = ${triggerCode(keybind)};
		</#if>
		</#list>

		public static void init() {
			FMLCommonHandler.instance().bus().register(new Client());
		}

		@cpw.mods.fml.common.eventhandler.SubscribeEvent
		public void onKeyInput(cpw.mods.fml.common.gameevent.InputEvent.KeyInputEvent event) {
			net.minecraft.client.Minecraft mc = net.minecraft.client.Minecraft.getMinecraft();
			if (mc.currentScreen != null || mc.thePlayer == null) {
				return;
			}
			if (org.lwjgl.input.Keyboard.isRepeatEvent()) {
				return;
			}
			boolean down = org.lwjgl.input.Keyboard.getEventKeyState();
			int key = org.lwjgl.input.Keyboard.getEventKey();
			<#list (types.keybinds![]) as keybind>
			<#assign raw = keybind.triggerKey.getUnmappedValue()>
			<#if !raw?starts_with("MOUSE") && (hasProcedure(keybind.onKeyPressed) || hasProcedure(keybind.onKeyReleased))>
			if (key == KEY_${keybind.getModElement().getRegistryNameUpper()}) {
				<#if hasProcedure(keybind.onKeyPressed)>
				if (down) {
					net.minecraft.entity.player.EntityPlayer entity = mc.thePlayer;
					net.minecraft.world.World world = entity.worldObj;
					double x = entity.posX;
					double y = entity.posY;
					double z = entity.posZ;
					<@procedureOBJToCode keybind.onKeyPressed/>
				}
				</#if>
				<#if hasProcedure(keybind.onKeyReleased)>
				if (!down) {
					net.minecraft.entity.player.EntityPlayer entity = mc.thePlayer;
					net.minecraft.world.World world = entity.worldObj;
					double x = entity.posX;
					double y = entity.posY;
					double z = entity.posZ;
					<@procedureOBJToCode keybind.onKeyReleased/>
				}
				</#if>
			}
			</#if>
			</#list>
		}

		@cpw.mods.fml.common.eventhandler.SubscribeEvent
		public void onMouseInput(cpw.mods.fml.common.gameevent.InputEvent.MouseInputEvent event) {
			net.minecraft.client.Minecraft mc = net.minecraft.client.Minecraft.getMinecraft();
			if (mc.currentScreen != null || mc.thePlayer == null) {
				return;
			}
			int button = org.lwjgl.input.Mouse.getEventButton();
			if (button < 0) {
				return;
			}
			boolean down = org.lwjgl.input.Mouse.getEventButtonState();
			<#list (types.keybinds![]) as keybind>
			<#assign raw = keybind.triggerKey.getUnmappedValue()>
			<#if raw?starts_with("MOUSE") && (hasProcedure(keybind.onKeyPressed) || hasProcedure(keybind.onKeyReleased))>
			if (button == ${triggerCode(keybind)}) {
				<#if hasProcedure(keybind.onKeyPressed)>
				if (down) {
					net.minecraft.entity.player.EntityPlayer entity = mc.thePlayer;
					net.minecraft.world.World world = entity.worldObj;
					double x = entity.posX;
					double y = entity.posY;
					double z = entity.posZ;
					<@procedureOBJToCode keybind.onKeyPressed/>
				}
				</#if>
				<#if hasProcedure(keybind.onKeyReleased)>
				if (!down) {
					net.minecraft.entity.player.EntityPlayer entity = mc.thePlayer;
					net.minecraft.world.World world = entity.worldObj;
					double x = entity.posX;
					double y = entity.posY;
					double z = entity.posZ;
					<@procedureOBJToCode keybind.onKeyReleased/>
				}
				</#if>
			}
			</#if>
			</#list>
		}
	}
}
<#-- @formatter:on -->
