<#-- @formatter:off -->
<#--
  Forge 1.7.10 command registration.

  load() runs once from preInit and registers client-side commands on the
  client only. registerServerCommands() is called from the mod's
  FMLServerStartingEvent handler and registers every non-client command on
  the server command manager. The client-side initializer is only touched
  from the client branch, so dedicated servers never load its classes.
-->
package ${package}.init;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.common.event.FMLServerStartingEvent;

public class ${JavaModName}Commands {

    private ${JavaModName}Commands() {
    }

    public static void load() {
        if (FMLCommonHandler.instance().getSide().isClient()) {
            ${JavaModName}ClientCommands.register();
        }
    }

    public static void registerServerCommands(FMLServerStartingEvent event) {
<#list (types.commands![]) as command>
<#if (command.type!"STANDARD") != "CLIENTSIDE">
        ${package}.command.${command.getModElement().getName()}Command.registerCommand(event);
</#if>
</#list>
    }
}
<#-- @formatter:on -->
