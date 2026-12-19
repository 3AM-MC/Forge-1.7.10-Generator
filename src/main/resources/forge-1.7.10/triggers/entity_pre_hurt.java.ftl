<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onEntityPreHurt(LivingHurtEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entity",
            "sourceentity": "(event.source.getSourceOfDamage() != null ? event.source.getSourceOfDamage() : (event.source.getEntity() != null ? event.source.getEntity() : event.entity))",
            "world": "event.entity.worldObj",
            "x": "event.entity.posX", "y": "event.entity.posY", "z": "event.entity.posZ",
            "amount": "event.ammount",
            "damagesource": "event.source"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

