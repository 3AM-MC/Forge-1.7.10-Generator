<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onPlayerInBed(PlayerSleepInBedEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entityPlayer",
            "world": "event.entityPlayer.worldObj",
            "x": "event.x", "y": "event.y", "z": "event.z",
            "px": "event.entityPlayer.posX", "py": "event.entityPlayer.posY", "pz": "event.entityPlayer.posZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

