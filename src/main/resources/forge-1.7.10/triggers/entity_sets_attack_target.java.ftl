<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onEntitySetsAttackTarget(LivingSetAttackTargetEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entityLiving",
            "sourceentity": "event.target",
            "world": "event.entityLiving.worldObj",
            "x": "event.entityLiving.posX", "y": "event.entityLiving.posY", "z": "event.entityLiving.posZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

