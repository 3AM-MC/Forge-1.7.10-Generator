<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onExplosionOccurs(ExplosionEvent.Start event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "world": "event.world",
            "x": "event.explosion.explosionX", "y": "event.explosion.explosionY", "z": "event.explosion.explosionZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

