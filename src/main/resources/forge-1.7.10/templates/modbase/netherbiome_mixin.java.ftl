<#-- @formatter:off -->
<#--
  Forge 1.7.10 Mixin example used by the generator's biome support.

  MCreator note: this file is regenerated on each build.

  Forge 1.7.10 has no biome registry and no data-driven Nether biome list: the
  Nether always reports BiomeGenBase.hell, so a generated biome can never
  influence Nether spawning through vanilla APIs alone. This Mixin injects at
  the return of World#getBiomeGenForCoords and, only in dimension -1 (the
  Nether), returns the first generated biome flagged as spawning in the Nether.
  World#getBiomeGenForCoords is also what vanilla uses for creature spawning
  and biome-dependent logic, so the flag becomes effective without touching
  world generation.

  The Mixin is declared in mixins.<modid>.json and only generated for mods
  that contain biome elements. It is harmless when no biome sets the flag
  (getNetherBiome() returns null and the original biome is kept).
-->
package ${package}.mixin;

import ${package}.init.${JavaModName}Biomes;
import net.minecraft.world.World;
import net.minecraft.world.biome.BiomeGenBase;
import org.spongepowered.asm.mixin.Mixin;
import org.spongepowered.asm.mixin.injection.At;
import org.spongepowered.asm.mixin.injection.Inject;
import org.spongepowered.asm.mixin.injection.callback.CallbackInfoReturnable;

@Mixin(World.class)
public class ${JavaModName}NetherBiomeMixin {

    @Inject(method = "getBiomeGenForCoords", at = @At("RETURN"), cancellable = true)
    private void ${JavaModName?lower_case}$getNetherBiome(int x, int z, CallbackInfoReturnable<BiomeGenBase> cir) {
        World world = (World) (Object) this;
        if (world.provider.dimensionId == -1) {
            BiomeGenBase netherBiome = ${JavaModName}Biomes.getNetherBiome();
            if (netherBiome != null) {
                cir.setReturnValue(netherBiome);
            }
        }
    }
}
<#-- @formatter:on -->
