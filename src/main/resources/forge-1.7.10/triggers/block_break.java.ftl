<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onBlockBreak(BlockEvent.BreakEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "world": "event.world",
            "entity": "event.getPlayer()",
            "blockstate": "new MCBlockState(event.block, event.blockMetadata)",
            "x": "event.x", "y": "event.y", "z": "event.z",
            "px": "(event.getPlayer() != null ? event.getPlayer().posX : event.x)",
            "py": "(event.getPlayer() != null ? event.getPlayer().posY : event.y)",
            "pz": "(event.getPlayer() != null ? event.getPlayer().posZ : event.z)"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

