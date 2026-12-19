<#include "procedures.java.ftl">
public class ${name}Procedure {
    private static final Map<UUID, Integer> lastExperienceLevels = new HashMap<UUID, Integer>();

    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onPlayerXpLevelChange(TickEvent.PlayerTickEvent event) {
        if (event.phase != TickEvent.Phase.END || !(event.player instanceof EntityPlayerMP) || event.player.worldObj.isRemote) {
            return;
        }
        UUID playerId = event.player.getUniqueID();
        int currentLevel = event.player.experienceLevel;
        Integer previousLevel = lastExperienceLevels.get(playerId);
        if (previousLevel == null) {
            lastExperienceLevels.put(playerId, currentLevel);
            return;
        }
        if (previousLevel.intValue() == currentLevel) {
            return;
        }
        lastExperienceLevels.put(playerId, currentLevel);
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.player",
            "world": "event.player.worldObj",
            "x": "event.player.posX", "y": "event.player.posY", "z": "event.player.posZ",
            "amount": "(double) (currentLevel - previousLevel.intValue())"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }

    @SubscribeEvent
    public void onPlayerLogOut(cpw.mods.fml.common.gameevent.PlayerEvent.PlayerLoggedOutEvent event) {
        if (event.player != null) {
            lastExperienceLevels.remove(event.player.getUniqueID());
        }
    }

