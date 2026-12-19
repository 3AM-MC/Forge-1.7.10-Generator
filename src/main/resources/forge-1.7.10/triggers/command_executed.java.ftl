<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onCommandExecuted(CommandEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "(event.sender instanceof Entity ? (Entity) event.sender : null)",
            "world": "event.sender.getEntityWorld()",
            "x": "event.sender.getPlayerCoordinates().posX",
            "y": "event.sender.getPlayerCoordinates().posY",
            "z": "event.sender.getPlayerCoordinates().posZ",
            "px": "event.sender.getPlayerCoordinates().posX",
            "py": "event.sender.getPlayerCoordinates().posY",
            "pz": "event.sender.getPlayerCoordinates().posZ",
            "command": "event.command.getCommandName()",
            "arguments": "event.parameters"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

