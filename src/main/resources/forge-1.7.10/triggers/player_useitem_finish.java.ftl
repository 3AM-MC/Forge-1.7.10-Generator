<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onPlayerUseItemFinish(PlayerUseItemEvent.Finish event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entityPlayer",
            "itemstack": "event.item",
            "world": "event.entityPlayer.worldObj",
            "x": "event.entityPlayer.posX", "y": "event.entityPlayer.posY", "z": "event.entityPlayer.posZ",
            "px": "event.entityPlayer.posX", "py": "event.entityPlayer.posY", "pz": "event.entityPlayer.posZ",
            "duration": "event.duration"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

