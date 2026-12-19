<#-- @formatter:off -->
<#--
  Forge 1.7.10 client-side command registration.

  Only loaded from the client branch of <JavaModName>Commands.load(); the
  class is stripped from dedicated servers by @SideOnly(Side.CLIENT).
-->
package ${package}.init;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraftforge.client.ClientCommandHandler;

@SideOnly(Side.CLIENT)
public class ${JavaModName}ClientCommands {

    private ${JavaModName}ClientCommands() {
    }

    public static void register() {
<#list (types.commands![]) as command>
<#if (command.type!"STANDARD") == "CLIENTSIDE">
        ClientCommandHandler.instance.registerCommand(new ${package}.command.${command.getModElement().getName()}Command());
</#if>
</#list>
    }
}
<#-- @formatter:on -->
