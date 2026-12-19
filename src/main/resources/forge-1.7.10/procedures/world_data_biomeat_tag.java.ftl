<#-- Checks the biome at the given position against a tag. Forge 1.7.10 has no biome tags; the common tags are translated to Forge BiomeDictionary types (and dimension checks for the built-in dimensions). Unknown tags read as false. -->
(new Object() {
    boolean matchesTag(String tag, World world, int bx, int by, int bz) {
        String _tag = tag == null ? "" : tag.trim().toLowerCase(java.util.Locale.ENGLISH);
        if (_tag.startsWith("#")) {
            _tag = _tag.substring(1);
        }
        if (_tag.startsWith("minecraft:")) {
            _tag = _tag.substring(10);
        } else if (_tag.startsWith("forge:")) {
            _tag = _tag.substring(6);
        }
        net.minecraft.world.biome.BiomeGenBase _biome = world.getBiomeGenForCoords(bx, bz);
        if ("is_overworld".equals(_tag)) {
            return world.provider.dimensionId == 0;
        }
        if ("is_nether".equals(_tag)) {
            return world.provider.dimensionId == -1 || _biome == net.minecraft.world.biome.BiomeGenBase.hell;
        }
        if ("is_end".equals(_tag)) {
            return world.provider.dimensionId == 1 || _biome == net.minecraft.world.biome.BiomeGenBase.sky;
        }
        if ("is_badlands".equals(_tag)) {
            _tag = "MESA";
        } else if ("is_taiga".equals(_tag)) {
            _tag = "CONIFEROUS";
        } else if ("is_hill".equals(_tag) || "is_hills".equals(_tag)) {
            _tag = "HILLS";
        } else if ("is_mountain".equals(_tag) || "is_mountains".equals(_tag)) {
            _tag = "MOUNTAIN";
        } else if ("is_frozen".equals(_tag)) {
            _tag = "FROZEN";
        } else if ("is_badlands_plateau".equals(_tag) || "is_wooded_badlands".equals(_tag)) {
            _tag = "MESA";
        } else if ("is_snowy".equals(_tag) || "is_snowy_plains".equals(_tag)) {
            _tag = "SNOWY";
        } else if ("is_old_growth_taiga".equals(_tag)) {
            _tag = "CONIFEROUS";
        } else if (_tag.startsWith("is_")) {
            _tag = _tag.substring(3);
        }
        try {
            return BiomeDictionary.isBiomeOfType(_biome, net.minecraftforge.common.BiomeDictionary.Type.valueOf(_tag.toUpperCase(java.util.Locale.ENGLISH)));
        } catch (Throwable ignored) {
            return false;
        }
    }
}.matchesTag(${input$tag}, world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z})))
