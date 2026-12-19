<#-- @formatter:off -->
<#--
  Forge 1.7.10 command element.

  The command is a plain CommandBase (ICommand) implementation. Server-side
  commands are registered on FMLServerStartingEvent through registerCommand;
  client-side commands are registered with ClientCommandHandler from the
  generated client initializer. Command behaviour is attached with procedures
  using the command_executed trigger (Forge posts CommandEvent before
  processCommand runs); the raw arguments reach those procedures through the
  trigger's command parameter dependencies.

  2026.3 command arguments are Brigadier based (1.13+). 1.7.10 has no command
  argument blockly templates, so the generated argscode is intentionally not
  emitted here and the argument editor is hidden by the definition.
-->
package ${package}.command;

import java.util.Collections;
import java.util.List;

import cpw.mods.fml.common.event.FMLServerStartingEvent;
import net.minecraft.command.CommandBase;
import net.minecraft.command.ICommandSender;

<#if (data.type!"STANDARD") == "CLIENTSIDE">
@cpw.mods.fml.relauncher.SideOnly(cpw.mods.fml.relauncher.Side.CLIENT)
</#if>
public class ${name}Command extends CommandBase {

	<#if (data.type!"STANDARD") != "CLIENTSIDE">
	public static void registerCommand(FMLServerStartingEvent event) {
		<#if (data.type!"STANDARD") == "MULTIPLAYER_ONLY">
		if (event.getServer().isDedicatedServer())
			event.registerServerCommand(new ${name}Command());
		<#elseif (data.type!"STANDARD") == "SINGLEPLAYER_ONLY">
		if (!event.getServer().isDedicatedServer())
			event.registerServerCommand(new ${name}Command());
		<#else>
		event.registerServerCommand(new ${name}Command());
		</#if>
	}
	</#if>

	<#if (data.type!"STANDARD") == "CLIENTSIDE">
	public static void registerClientCommand() {
		net.minecraftforge.client.ClientCommandHandler.instance.registerCommand(new ${name}Command());
	}
	</#if>

	@Override
	public String getCommandName() {
		return "${JavaConventions.escapeStringForJava(data.commandName!"")}";
	}

	@Override
	public String getCommandUsage(ICommandSender sender) {
		return "/${JavaConventions.escapeStringForJava(data.commandName!"")}";
	}

	@Override
	public int getRequiredPermissionLevel() {
		return <#if (data.permissionLevel!"No requirement") == "No requirement">0<#else>${data.permissionLevel}</#if>;
	}

	@Override
	public void processCommand(ICommandSender sender, String[] args) {
		/*
		 * Forge posts CommandEvent before this method is called, so procedures
		 * attached with the command_executed trigger already ran with the raw
		 * arguments. CommandParameters keeps the latest invocation for the
		 * 1.12.2-style command parameter helpers.
		 */
		CommandParameters.VALUES.clear();
		for (int i = 0; i < args.length; i++)
			CommandParameters.VALUES.put(Integer.toString(i), args[i]);
		CommandParameters.SENDER = sender;
		CommandParameters.ARGS = args;
	}

	@Override
	public List addTabCompletionOptions(ICommandSender sender, String[] args) {
		return Collections.emptyList();
	}

	@Override
	public boolean isUsernameIndex(String[] args, int index) {
		return false;
	}
}
<#-- @formatter:on -->
