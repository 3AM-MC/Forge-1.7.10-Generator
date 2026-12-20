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
     * Vanilla 1.7.10 only ships 32 potion entries (1-23 are used by vanilla),
     * which is not enough for a mod that registers several effects and potion
     * variants. The potion table is a static array reference, so it can be
     * replaced with a larger copy. The field is looked up by type so this also
     * works after obfuscation.
     */
    private static void ensurePotionCapacity(int minimum) {
        if (Potion.potionTypes.length >= minimum) {
            return;
        }
        try {
            java.lang.reflect.Field tableField = null;
            for (java.lang.reflect.Field candidate : Potion.class.getDeclaredFields()) {
                if (java.lang.reflect.Modifier.isStatic(candidate.getModifiers()) && candidate.getType() == Potion[].class) {
                    tableField = candidate;
                    break;
                }
            }
            if (tableField == null) {
                throw new IllegalStateException("Potion table field was not found");
            }
            tableField.setAccessible(true);
            try {
                java.lang.reflect.Field modifiersField = java.lang.reflect.Field.class.getDeclaredField("modifiers");
                modifiersField.setAccessible(true);
                modifiersField.setInt(tableField, tableField.getModifiers() & ~java.lang.reflect.Modifier.FINAL);
            } catch (NoSuchFieldException ignored) {
                // Java versions without a mutable modifiers field fall through to set().
            }
            int newLength = Math.min(127, Math.max(minimum, Math.min(127, Potion.potionTypes.length * 2)));
            tableField.set(null, java.util.Arrays.copyOf(Potion.potionTypes, newLength));
        } catch (Exception exception) {
            throw new IllegalStateException("Could not extend Potion.potionTypes beyond " + Potion.potionTypes.length, exception);
        }
    }

    /**
     * Returns the highest unused potion id from Potion.potionTypes, growing the
     * table when all 32 vanilla entries are already in use.
     *
     * @throws IllegalStateException when the network id limit is reached
     */
    public static int nextFreePotionId() {
        for (int id = Potion.potionTypes.length - 1; id >= 0; id--) {
            if (Potion.potionTypes[id] == null) {
                return id;
            }
        }
        if (Potion.potionTypes.length >= 127) {
            throw new IllegalStateException("No free potion id is available in Potion.potionTypes");
        }
        ensurePotionCapacity(Potion.potionTypes.length + 1);
        return nextFreePotionId();
    }

    public static void init() {
        // Potion instances register themselves when this class is initialized.
    }

}
<#-- @formatter:on -->
