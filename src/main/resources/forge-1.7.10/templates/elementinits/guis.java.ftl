<#-- @formatter:off -->
<#--
  Forge 1.7.10 GUI registration, the lightweight GUI state channel used by text
  fields, checkboxes, sliders and GUI procedure blocks, and the server-thread
  event queue for GUI button/slider/slot messages.

  State values are kept per player (server) or per open GUI (client). Widgets
  send their changes to the server and the server pushes changes made by
  procedures back to the client.
-->
package ${package}.init;

import java.util.HashMap;
import java.util.Map;
import java.util.Queue;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ConcurrentLinkedQueue;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.player.EntityPlayerMP;
import net.minecraft.world.World;
import cpw.mods.fml.common.network.ByteBufUtils;
import cpw.mods.fml.common.network.NetworkRegistry;
import cpw.mods.fml.common.network.simpleimpl.IMessage;
import cpw.mods.fml.common.network.simpleimpl.IMessageHandler;
import cpw.mods.fml.common.network.simpleimpl.MessageContext;
import cpw.mods.fml.common.network.simpleimpl.SimpleNetworkWrapper;
import cpw.mods.fml.relauncher.Side;
import io.netty.buffer.ByteBuf;

import ${package}.${JavaModName};

<#-- FML channel names are kept short so long mod ids never hit networking name limits. -->
<#assign channelName = modid>
<#if channelName?length gt 20>
	<#assign channelName = channelName?substring(0, 20)>
</#if>
public class ${JavaModName}GUIs {

	public static final SimpleNetworkWrapper PACKET_HANDLER = NetworkRegistry.INSTANCE.newSimpleChannel("${channelName}");

	private static int networkId = 0;

	<#assign guiId = 0>
	<#list (types.guis![]) as gui>
	public static final int ${gui.getModElement().getRegistryNameUpper()}_ID = ${guiId};
	<#assign guiId += 1>
	</#list>

	public static void init() {
		registerMessage(StateHandler.class, StateMessage.class, Side.SERVER);
		registerMessage(StateUpdateHandler.class, StateUpdateMessage.class, Side.CLIENT);
		<#list (types.guis![]) as gui>
		${package}.network.${gui.getModElement().getName()}GuiMessages.register();
		</#list>
		NetworkRegistry.INSTANCE.registerGuiHandler(${JavaModName}.instance, new ${JavaModName}GuiHandler());
	}

	@SuppressWarnings({ "unchecked", "rawtypes" })
	public static void registerMessage(Class handler, Class message, Side side) {
		PACKET_HANDLER.registerMessage(handler, message, networkId++, side);
	}

	public static void open(EntityPlayer player, int id, World world, int x, int y, int z) {
		if (player instanceof EntityPlayerMP && id >= 0)
			((EntityPlayerMP) player).openGui(${JavaModName}.instance, id, world, x, y, z);
	}

	public static int idForName(String name) {
		<#list (types.guis![]) as gui>
		if ("${gui.getModElement().getName()}".equals(name) || "${gui.getModElement().getRegistryName()}".equals(name))
			return ${gui.getModElement().getRegistryNameUpper()}_ID;
		</#list>
		return -1;
	}

	public static class State {

		private static final Map<UUID, Map<String, Object>> SERVER = new ConcurrentHashMap<>();
		private static final Map<String, Object> CLIENT = new HashMap<>();
		private static final Map<UUID, Queue<Runnable>> EVENTS = new ConcurrentHashMap<>();

		private static Map<String, Object> serverMap(EntityPlayer player) {
			return SERVER.computeIfAbsent(player.getUniqueID(), key -> new ConcurrentHashMap<>());
		}

		public static void clearServer(EntityPlayer player) {
			SERVER.remove(player.getUniqueID());
		}

		public static void clearClient() {
			CLIENT.clear();
		}

		public static void putServer(EntityPlayer player, String key, int type, Object value) {
			serverMap(player).put(key, value);
		}

		public static void putClient(String key, Object value) {
			CLIENT.put(key, value);
		}

		public static void setServerAndSync(EntityPlayer player, String key, int type, Object value) {
			putServer(player, key, type, value);
			if (player instanceof EntityPlayerMP)
				PACKET_HANDLER.sendTo(new StateUpdateMessage(key, type, value), (EntityPlayerMP) player);
		}

		public static void sendToServer(String key, int type, Object value) {
			PACKET_HANDLER.sendToServer(new StateMessage(key, type, value));
		}

		public static String getServerString(EntityPlayer player, String key, String fallback) {
			Object value = serverMap(player).get(key);
			return value instanceof String ? (String) value : fallback;
		}

		public static boolean getServerBoolean(EntityPlayer player, String key, boolean fallback) {
			Object value = serverMap(player).get(key);
			return value instanceof Boolean ? (Boolean) value : fallback;
		}

		public static double getServerDouble(EntityPlayer player, String key, double fallback) {
			Object value = serverMap(player).get(key);
			return value instanceof Number ? ((Number) value).doubleValue() : fallback;
		}

		public static String getClientString(String key, String fallback) {
			Object value = CLIENT.get(key);
			return value instanceof String ? (String) value : fallback;
		}

		public static Boolean getClientBoolean(String key) {
			Object value = CLIENT.get(key);
			return value instanceof Boolean ? (Boolean) value : null;
		}

		public static Double getClientDouble(String key) {
			Object value = CLIENT.get(key);
			return value instanceof Number ? ((Number) value).doubleValue() : null;
		}

		public static void enqueue(EntityPlayer player, Runnable task) {
			if (player == null || task == null)
				return;
			EVENTS.computeIfAbsent(player.getUniqueID(), key -> new ConcurrentLinkedQueue<>()).add(task);
		}

		public static void drainEvents(EntityPlayer player) {
			if (player == null)
				return;
			Queue<Runnable> queue = EVENTS.get(player.getUniqueID());
			if (queue == null)
				return;
			Runnable task;
			while ((task = queue.poll()) != null) {
				try {
					task.run();
				} catch (RuntimeException exception) {
					exception.printStackTrace();
				}
			}
		}

		public static void clearEvents(EntityPlayer player) {
			if (player != null)
				EVENTS.remove(player.getUniqueID());
		}
	}

	public static class StateMessage implements IMessage {

		String key;
		int type;
		String sval;
		double dval;
		boolean bval;

		public StateMessage() {
		}

		public StateMessage(String key, int type, Object value) {
			this.key = key;
			this.type = type;
			if (value instanceof String)
				this.sval = (String) value;
			else if (value instanceof Number)
				this.dval = ((Number) value).doubleValue();
			else if (value instanceof Boolean)
				this.bval = (Boolean) value;
		}

		@Override public void fromBytes(ByteBuf buffer) {
			this.key = ByteBufUtils.readUTF8String(buffer);
			this.type = buffer.readInt();
			this.sval = ByteBufUtils.readUTF8String(buffer);
			this.dval = buffer.readDouble();
			this.bval = buffer.readBoolean();
		}

		@Override public void toBytes(ByteBuf buffer) {
			ByteBufUtils.writeUTF8String(buffer, this.key == null ? "" : this.key);
			buffer.writeInt(this.type);
			ByteBufUtils.writeUTF8String(buffer, this.sval == null ? "" : this.sval);
			buffer.writeDouble(this.dval);
			buffer.writeBoolean(this.bval);
		}

		public Object value() {
			if (this.type == 0)
				return this.sval;
			if (this.type == 1)
				return this.bval;
			return this.dval;
		}
	}

	public static class StateUpdateMessage extends StateMessage {
		public StateUpdateMessage() {
		}

		public StateUpdateMessage(String key, int type, Object value) {
			super(key, type, value);
		}
	}

	public static class StateHandler implements IMessageHandler<StateMessage, IMessage> {
		@Override public IMessage onMessage(StateMessage message, MessageContext context) {
			EntityPlayerMP player = context.getServerHandler().playerEntity;
			// Store immediately on the network thread. The GUI close packet is
			// handled on the server thread, so deferring this update could let
			// onContainerClosed read the previous value.
			State.putServer(player, message.key, message.type, message.value());
			return null;
		}
	}

	public static class StateUpdateHandler implements IMessageHandler<StateUpdateMessage, IMessage> {
		@Override public IMessage onMessage(StateUpdateMessage message, MessageContext context) {
			State.putClient(message.key, message.value());
			return null;
		}
	}

}
<#-- @formatter:on -->
