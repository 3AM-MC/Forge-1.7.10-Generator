<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom villager professions.

  Ids are allocated in load() so they never collide with the five vanilla
  professions or with ids registered by other mods. Skins are registered from a
  @SideOnly(Side.CLIENT) helper that is loaded reflectively on the client only.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import java.util.HashMap;
import java.util.Map;
import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.common.registry.VillagerRegistry;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;

public class ${JavaModName}VillagerProfessions {

	/** Profession ids allocated by this mod, keyed by mod element name. */
	private static final Map<String, Integer> REGISTERED_IDS = new HashMap<String, Integer>();

	<#list (types.villagerprofessions![]) as profession>
	public static int ${profession.getModElement().getRegistryNameUpper()}_ID = -1;
	</#list>

	private ${JavaModName}VillagerProfessions() {
	}

	/** Returns the allocated 1.7.10 profession id for a custom profession element, or -1. */
	public static int idOf(String elementName) {
		Integer id = REGISTERED_IDS.get(elementName);
		return id == null ? -1 : id.intValue();
	}

	public static void load() {
		int nextId = 100;
		<#list (types.villagerprofessions![]) as profession>
		while (VillagerRegistry.getRegisteredVillagers().contains(Integer.valueOf(nextId))) {
			nextId++;
		}
		VillagerRegistry.instance().registerVillagerId(nextId);
		${profession.getModElement().getRegistryNameUpper()}_ID = nextId;
		REGISTERED_IDS.put("${profession.getModElement().getName()}", Integer.valueOf(nextId));
		nextId++;
		</#list>
		if (FMLCommonHandler.instance().getSide().isClient()) {
			try {
				Class.forName("${package}.init.${JavaModName}VillagerProfessions$Client").getMethod("registerSkins").invoke(null);
			} catch (Exception e) {
				e.printStackTrace();
			}
		}
	}

	@SideOnly(Side.CLIENT)
	public static class Client {
		public static void registerSkins() {
			<#list (types.villagerprofessions![]) as profession>
			VillagerRegistry.instance().registerVillagerSkin(${profession.getModElement().getRegistryNameUpper()}_ID,
					new net.minecraft.util.ResourceLocation("${modid}:textures/entity/villager/profession/${profession.getModElement().getRegistryName()}.png"));
			</#list>
		}
	}
}
<#-- @formatter:on -->
