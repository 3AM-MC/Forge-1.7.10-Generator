<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onGemDropped(net.minecraftforge.event.entity.item.ItemTossEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.player",
            "world": "event.player.worldObj",
            "x": "event.player.posX", "y": "event.player.posY", "z": "event.player.posZ",
            "itemstack": "event.entityItem.getEntityItem()"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

