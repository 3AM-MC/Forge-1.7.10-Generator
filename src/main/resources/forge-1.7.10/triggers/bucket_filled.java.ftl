<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onBucketFilled(FillBucketEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entityPlayer",
            "world": "event.world",
            "x": "(event.target != null ? event.target.blockX : event.entityPlayer.posX)",
            "y": "(event.target != null ? event.target.blockY : event.entityPlayer.posY)",
            "z": "(event.target != null ? event.target.blockZ : event.entityPlayer.posZ)",
            "px": "event.entityPlayer.posX", "py": "event.entityPlayer.posY", "pz": "event.entityPlayer.posZ",
            "itemstack": "event.current"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

