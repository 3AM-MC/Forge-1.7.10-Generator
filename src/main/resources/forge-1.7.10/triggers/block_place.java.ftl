<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onBlockPlace(BlockEvent.PlaceEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "world": "event.world",
            "entity": "event.player",
            "blockstate": "new MCBlockState(event.placedBlock != null ? event.placedBlock : event.block, event.blockMetadata)",
            "placedagainst": "new MCBlockState(event.placedAgainst, 0)",
            "x": "event.x", "y": "event.y", "z": "event.z",
            "px": "event.player.posX", "py": "event.player.posY", "pz": "event.player.posZ"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

