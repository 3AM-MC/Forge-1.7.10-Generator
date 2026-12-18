<#-- @formatter:off -->
<#--
  Forge 1.7.10 potion effect registration.

  Forge 1.7.10 has no potion registry call: every Potion instance stores itself
  in Potion.potionTypes[id] from its constructor. This class allocates a free
  id per generated effect and keeps the instances alive in static fields.
  Calling init() forces class initialization, after which all effects are in
  place; the mod pre-init hook calls it when at least one potion effect exists.

  MCreator note: this file is regenerated on each build.
-->
package ${package}.init;

import net.minecraft.potion.Potion;

public class ${JavaModName}PotionEffects {

<#list (potioneffects![]) as effect>
    public static final Potion ${effect.getModElement().getRegistryNameUpper()} = new ${package}.potion.${effect.getModElement().getName()}MobEffect();
</#list>

    /**
     * Returns the highest unused potion id. Potion ids are limited to the 32
     * entries of Potion.potionTypes; vanilla occupies ids 1-23, so ids 24-31
     * and the unused id 0 are scanned from the end of the table. Other mods may
     * already have taken some of them.
     *
     * @throws IllegalStateException when no free potion id is left
     */
    public static int nextFreePotionId() {
        for (int id = Potion.potionTypes.length - 1; id >= 0; id--) {
            if (Potion.potionTypes[id] == null) {
                return id;
            }
        }
        throw new IllegalStateException("No free potion id is available in Potion.potionTypes");
    }

    public static void init() {
        // Potion instances register themselves when this class is initialized.
    }

}
<#-- @formatter:on -->
