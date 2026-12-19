<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onPlayerTicks(TickEvent.PlayerTickEvent event) {
        if (event.phase != TickEvent.Phase.END) {
            return;
        }
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "world": "event.player.worldObj",
            "entity": "event.player",
            "x": "event.player.posX", "y": "event.player.posY", "z": "event.player.posZ",
            "px": "event.player.posX", "py": "event.player.posY", "pz": "event.player.posZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

