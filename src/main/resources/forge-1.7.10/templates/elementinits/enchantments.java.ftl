<#-- @formatter:off -->
<#--
  Forge 1.7.10 enchantment registration.

  Forge 1.7.10 has no enchantment registry: the Enchantment constructor stores
  each instance in Enchantment.enchantmentsList at the id passed to super(...).
  This class allocates a free id per generated enchantment, keeps the instances
  alive in static fields and adds the ones sold by villagers to
  Enchantment.enchantmentsBookList.

  MCreator note: this file is regenerated on each build.
-->
package ${package}.init;

import net.minecraft.enchantment.Enchantment;

public class ${JavaModName}Enchantments {

<#list (types.enchantments![]) as enchantment>
    public static final Enchantment ${enchantment.getModElement().getRegistryNameUpper()} = new ${package}.enchantment.${enchantment.getModElement().getName()}Enchantment();
</#list>

    /**
     * Returns the highest unused enchantment id. Enchantment ids are limited to
     * the 256 entries of Enchantment.enchantmentsList; vanilla occupies ids
     * 0-7, 16-21, 32-35, 48-51, 61 and 62, and other mods may occupy more, so
     * the whole table is scanned.
     *
     * @throws IllegalStateException when no free enchantment id is left
     */
    public static int nextFreeEnchantmentId() {
        for (int id = Enchantment.enchantmentsList.length - 1; id >= 0; id--) {
            if (Enchantment.enchantmentsList[id] == null) {
                return id;
            }
        }
        throw new IllegalStateException("No free enchantment id is available in Enchantment.enchantmentsList");
    }

    public static void init() {
<#list (types.enchantments![]) as enchantment>
<#if (enchantment.canVillagerTrade)!true>
        Enchantment.addToBookList(${enchantment.getModElement().getRegistryNameUpper()});
</#if>
</#list>
    }

}
<#-- @formatter:on -->
