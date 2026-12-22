<#-- @formatter:off -->
<#--
  Forge 1.7.10 GUI event channel: button clicks, slider moves and slot events
  are sent from the GuiWindow to the server, where the matching procedure runs
  on the server thread right before the container is ticked.

  Local names exposed to the procedures follow the MCreator GUI event
  signatures (entity, world, x, y, z, buttonID / sliderID / value / slot /
  changeType / meta / amount).
-->
<#include "/procedures.java.ftl">
<#assign usesProcedures = false>
<#list data.getComponentsOfType("Button") as component>
	<#if hasProcedure(component.onClick)><#assign usesProcedures = true></#if>
</#list>
<#list data.getComponentsOfType("ImageButton") as component>
	<#if hasProcedure(component.onClick)><#assign usesProcedures = true></#if>
</#list>
<#list data.getComponentsOfType("Slider") as component>
	<#if hasProcedure(component.whenSliderMoves)><#assign usesProcedures = true></#if>
</#list>
<#list data.components as component>
	<#if component.getClass().getSimpleName()?ends_with("Slot")>
		<#if hasProcedure(component.onSlotChanged) || hasProcedure(component.onTakenFromSlot) || hasProcedure(component.onStackTransfer)><#assign usesProcedures = true></#if>
	</#if>
</#list>
package ${package}.network;

import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.player.EntityPlayerMP;
import net.minecraft.world.World;
import cpw.mods.fml.common.network.simpleimpl.IMessage;
import cpw.mods.fml.common.network.simpleimpl.IMessageHandler;
import cpw.mods.fml.common.network.simpleimpl.MessageContext;
import cpw.mods.fml.relauncher.Side;
import io.netty.buffer.ByteBuf;

import ${package}.${JavaModName};
import ${package}.init.${JavaModName}GUIs;
<#if usesProcedures>
import ${package}.procedures.*;
</#if>

public class ${name}GuiMessages {

	public static void register() {
		<#if data.hasButtonEvents()>
		${JavaModName}GUIs.registerMessage(ButtonHandler.class, ButtonMessage.class, Side.SERVER);
		</#if>
		<#if data.hasSliderEvents()>
		${JavaModName}GUIs.registerMessage(SliderHandler.class, SliderMessage.class, Side.SERVER);
		</#if>
		<#if data.hasSlotEvents()>
		${JavaModName}GUIs.registerMessage(SlotHandler.class, SlotMessage.class, Side.SERVER);
		</#if>
	}

	<#if data.hasButtonEvents() || data.hasSliderEvents() || data.hasSlotEvents()>
	<#-- The player's open container is the authority for which GUI session may dispatch an event. -->
	private static boolean isCurrentContainer(EntityPlayer player, int x, int y, int z) {
		if (player == null || !(player.openContainer instanceof ${package}.client.gui.${name}Gui.ContainerMod))
			return false;
		${package}.client.gui.${name}Gui.ContainerMod container = (${package}.client.gui.${name}Gui.ContainerMod) player.openContainer;
		return container.x == x && container.y == y && container.z == z;
	}
	</#if>

	<#if data.hasButtonEvents()>
	public static void sendButton(int id, int x, int y, int z) {
		${JavaModName}GUIs.PACKET_HANDLER.sendToServer(new ButtonMessage(id, x, y, z));
	}

	public static void handleButton(EntityPlayer entity, int buttonID, int x, int y, int z) {
		World world = entity.worldObj;
		int id = buttonID;
		<#assign buttonId = 0>
		<#list data.getComponentsOfType("Button") as component>
		if (id == ${buttonId}) {
			<#if hasProcedure(component.onClick)>
			<@procedureOBJToCode component.onClick/>
			</#if>
			return;
		}
		<#assign buttonId += 1>
		</#list>
		<#list data.getComponentsOfType("ImageButton") as component>
		if (id == ${buttonId}) {
			<#if hasProcedure(component.onClick)>
			<@procedureOBJToCode component.onClick/>
			</#if>
			return;
		}
		<#assign buttonId += 1>
		</#list>
	}

	public static class ButtonMessage implements IMessage {
		int id, x, y, z;

		public ButtonMessage() {
		}

		public ButtonMessage(int id, int x, int y, int z) {
			this.id = id;
			this.x = x;
			this.y = y;
			this.z = z;
		}

		@Override public void fromBytes(ByteBuf buffer) {
			this.id = buffer.readInt();
			this.x = buffer.readInt();
			this.y = buffer.readInt();
			this.z = buffer.readInt();
		}

		@Override public void toBytes(ByteBuf buffer) {
			buffer.writeInt(this.id);
			buffer.writeInt(this.x);
			buffer.writeInt(this.y);
			buffer.writeInt(this.z);
		}
	}

	public static class ButtonHandler implements IMessageHandler<ButtonMessage, IMessage> {
		@Override public IMessage onMessage(final ButtonMessage message, MessageContext context) {
			final EntityPlayerMP player = context.getServerHandler().playerEntity;
			${JavaModName}GUIs.State.enqueue(player, new Runnable() {
				@Override public void run() {
					if (!isCurrentContainer(player, message.x, message.y, message.z))
						return;
					handleButton(player, message.id, message.x, message.y, message.z);
				}
			});
			return null;
		}
	}
	</#if>

	<#if data.hasSliderEvents()>
	public static void sendSlider(int id, double value, int x, int y, int z) {
		${JavaModName}GUIs.PACKET_HANDLER.sendToServer(new SliderMessage(id, value, x, y, z));
	}

	public static void handleSlider(EntityPlayer entity, int sliderID, double value, int x, int y, int z) {
		World world = entity.worldObj;
		int id = sliderID;
		<#assign sliderId = 0>
		<#list data.getComponentsOfType("Slider") as component>
		if (id == ${sliderId}) {
			// Drop malformed or out-of-range values before any procedure can observe them.
			if (!Double.isFinite(value) || value < ${component.min?c} || value > ${component.max?c})
				return;
			<#if hasProcedure(component.whenSliderMoves)>
			<@procedureOBJToCode component.whenSliderMoves/>
			</#if>
			return;
		}
		<#assign sliderId += 1>
		</#list>
	}

	public static class SliderMessage implements IMessage {
		int id, x, y, z;
		double value;

		public SliderMessage() {
		}

		public SliderMessage(int id, double value, int x, int y, int z) {
			this.id = id;
			this.value = value;
			this.x = x;
			this.y = y;
			this.z = z;
		}

		@Override public void fromBytes(ByteBuf buffer) {
			this.id = buffer.readInt();
			this.value = buffer.readDouble();
			this.x = buffer.readInt();
			this.y = buffer.readInt();
			this.z = buffer.readInt();
		}

		@Override public void toBytes(ByteBuf buffer) {
			buffer.writeInt(this.id);
			buffer.writeDouble(this.value);
			buffer.writeInt(this.x);
			buffer.writeInt(this.y);
			buffer.writeInt(this.z);
		}
	}

	public static class SliderHandler implements IMessageHandler<SliderMessage, IMessage> {
		@Override public IMessage onMessage(final SliderMessage message, MessageContext context) {
			final EntityPlayerMP player = context.getServerHandler().playerEntity;
			${JavaModName}GUIs.State.enqueue(player, new Runnable() {
				@Override public void run() {
					if (!isCurrentContainer(player, message.x, message.y, message.z))
						return;
					handleSlider(player, message.id, message.value, message.x, message.y, message.z);
				}
			});
			return null;
		}
	}
	</#if>

	<#if data.hasSlotEvents()>
	public static void sendSlot(int id, int type, int meta, int x, int y, int z) {
		${JavaModName}GUIs.PACKET_HANDLER.sendToServer(new SlotMessage(id, type, meta, x, y, z));
	}

	public static void handleSlot(EntityPlayer entity, int slot, int changeType, int meta, int x, int y, int z) {
		World world = entity.worldObj;
		int id = slot;
		int slotid = slot;
		int type = changeType;
		int amount = meta;
		<#list data.components as component>
		<#if component.getClass().getSimpleName()?ends_with("Slot")>
			<#if hasProcedure(component.onSlotChanged)>
		if (slotid == ${component.id} && type == 0) {
			<@procedureOBJToCode component.onSlotChanged/>
		}
			</#if>
			<#if hasProcedure(component.onTakenFromSlot)>
		if (slotid == ${component.id} && type == 1) {
			<@procedureOBJToCode component.onTakenFromSlot/>
		}
			</#if>
			<#if hasProcedure(component.onStackTransfer)>
		if (slotid == ${component.id} && type == 2) {
			<@procedureOBJToCode component.onStackTransfer/>
		}
			</#if>
		</#if>
		</#list>
	}

	public static class SlotMessage implements IMessage {
		int id, type, meta, x, y, z;

		public SlotMessage() {
		}

		public SlotMessage(int id, int type, int meta, int x, int y, int z) {
			this.id = id;
			this.type = type;
			this.meta = meta;
			this.x = x;
			this.y = y;
			this.z = z;
		}

		@Override public void fromBytes(ByteBuf buffer) {
			this.id = buffer.readInt();
			this.type = buffer.readInt();
			this.meta = buffer.readInt();
			this.x = buffer.readInt();
			this.y = buffer.readInt();
			this.z = buffer.readInt();
		}

		@Override public void toBytes(ByteBuf buffer) {
			buffer.writeInt(this.id);
			buffer.writeInt(this.type);
			buffer.writeInt(this.meta);
			buffer.writeInt(this.x);
			buffer.writeInt(this.y);
			buffer.writeInt(this.z);
		}
	}

	public static class SlotHandler implements IMessageHandler<SlotMessage, IMessage> {
		@Override public IMessage onMessage(final SlotMessage message, MessageContext context) {
			final EntityPlayerMP player = context.getServerHandler().playerEntity;
			${JavaModName}GUIs.State.enqueue(player, new Runnable() {
				@Override public void run() {
					if (!isCurrentContainer(player, message.x, message.y, message.z))
						return;
					handleSlot(player, message.id, message.type, message.meta, message.x, message.y, message.z);
				}
			});
			return null;
		}
	}
	</#if>

}
<#-- @formatter:on -->
