<#-- @formatter:off -->
<#--
  Forge 1.7.10 dimension registration.

  MCreator note: this file is regenerated on each build.

  Forge 1.7.10 registers dimensions in two steps:
   1. DimensionManager.registerProviderType(providerTypeId, providerClass, keepLoaded)
      makes the WorldProvider subclass known and tells Forge whether the
      dimension should stay loaded while no player is inside.
   2. DimensionManager.registerDimension(dimensionId, providerTypeId) binds a
      numeric dimension id to that provider type.

  The first free numeric id >= 2 is allocated at runtime (vanilla occupies
  0, -1 and 1). The provider type id reuses the dimension id when possible and
  otherwise advances until registerProviderType accepts it. Server worlds are
  therefore loaded on demand through DimensionManager.initDimension when a
  player travels to the dimension.

  The class also registers the generated portal blocks and portal igniter
  items, because those are part of the dimension element rather than regular
  block/item elements.

  init() must be called in preInit, after the biome initializer (a dimension
  using generated biomes needs them registered before its chunks are created)
  and before any player can travel.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.item.Item;
import net.minecraft.world.WorldProvider;
import net.minecraftforge.common.DimensionManager;
<#list dimensions as dimension>
import ${package}.world.dimension.${dimension.getModElement().getName()}WorldProvider;
</#list>

<#assign anyPortalEnabled = false>
<#list dimensions as dimension>
<#if (dimension.enablePortal!true)>
<#assign anyPortalEnabled = true>
</#if>
</#list>

public class ${JavaModName}Dimensions {

    /** Right-click travel via the generated portal block and igniter is enabled. */
    public static final boolean ENABLE_PORTALS = ${anyPortalEnabled?c};

<#list dimensions as dimension>
    /** Numeric dimension id assigned at runtime by init(); starts as a placeholder. */
    public static int ${dimension.getModElement().getRegistryNameUpper()} = 2;
<#if (dimension.enablePortal!true)>
    public static final ${package}.block.${dimension.getModElement().getName()}PortalBlock ${dimension.getModElement().getRegistryNameUpper()}_PORTAL = new ${package}.block.${dimension.getModElement().getName()}PortalBlock();
</#if>
<#if (dimension.enablePortal!true) && (dimension.enableIgniter!true)>
    public static final Item ${dimension.getModElement().getRegistryNameUpper()}_IGNITER = new ${package}.item.${dimension.getModElement().getName()}Item();
</#if>
</#list>

    private static boolean initialized = false;

    /**
     * Registers portal blocks, igniter items and all generated dimensions.
     * Safe to call more than once; only the first call has an effect.
     */
    public static void init() {
        if (initialized) {
            return;
        }
        initialized = true;

<#list dimensions as dimension>
<#if (dimension.enablePortal!true)>
        GameRegistry.registerBlock(${dimension.getModElement().getRegistryNameUpper()}_PORTAL, "${dimension.getModElement().getRegistryName()}_portal");
</#if>
<#if (dimension.enablePortal!true) && (dimension.enableIgniter!true)>
        GameRegistry.registerItem(${dimension.getModElement().getRegistryNameUpper()}_IGNITER, "${dimension.getModElement().getRegistryName()}");
</#if>
</#list>
<#list dimensions as dimension>
        ${dimension.getModElement().getRegistryNameUpper()} = register(${dimension.getModElement().getName()}WorldProvider.class);
</#list>
    }

    /**
     * Allocates the lowest unused dimension id >= 2, registers a unique
     * provider type for the given provider class and binds both together.
     */
    private static int register(Class<? extends WorldProvider> providerClass) {
        int dimensionId = 2;
        while (DimensionManager.isDimensionRegistered(dimensionId)) {
            dimensionId++;
        }
        int providerTypeId = dimensionId;
        while (!DimensionManager.registerProviderType(providerTypeId, providerClass, true)) {
            providerTypeId++;
            if (providerTypeId > 32000) {
                throw new IllegalStateException("No free Forge 1.7.10 dimension provider type id left for " + providerClass.getName());
            }
        }
        DimensionManager.registerDimension(dimensionId, providerTypeId);
        return dimensionId;
    }
}
<#-- @formatter:on -->
