<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onEntityTicks(LivingEvent.LivingUpdateEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "world": "event.entityLiving.worldObj",
            "entity": "event.entityLiving",
            "x": "event.entityLiving.posX", "y": "event.entityLiving.posY", "z": "event.entityLiving.posZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

