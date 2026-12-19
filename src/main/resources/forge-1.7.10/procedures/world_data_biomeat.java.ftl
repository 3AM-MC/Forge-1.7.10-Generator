<#-- Checks whether the biome at the given position is the selected biome. -->
<#assign _biomes = {
    "ocean": "ocean", "plains": "plains", "desert": "desert", "mountains": "extremeHills", "forest": "forest",
    "taiga": "taiga", "swamp": "swampland", "river": "river", "nether": "hell", "the_end": "sky",
    "frozen_ocean": "frozenOcean", "frozen_river": "frozenRiver", "snowy_tundra": "icePlains",
    "ice_mountains": "iceMountains", "mushroom_fields": "mushroomIsland", "mushroom_island_shore": "mushroomIslandShore",
    "beaches": "beach", "desert_hills": "desertHills", "forest_hills": "forestHills", "taiga_hills": "taigaHills",
    "extreme_hills_edge": "extremeHillsEdge", "jungle": "jungle", "jungle_hills": "jungleHills", "jungle_edge": "jungleEdge",
    "deep_ocean": "deepOcean", "stone_beach": "stoneBeach", "cold_beach": "coldBeach",
    "birch_forest": "birchForest", "birch_forest_hills": "birchForestHills", "roofed_forest": "roofedForest",
    "taiga_cold": "coldTaiga", "taiga_cold_hills": "coldTaigaHills", "redwood_taiga": "megaTaiga",
    "redwood_taiga_hills": "megaTaigaHills", "extreme_hills_with_trees": "extremeHillsPlus",
    "savanna": "savanna", "savanna_rock": "savannaPlateau", "badlands": "mesa", "wooded_badlands_plateau": "mesaPlateau_F",
    "mutated_plains": "icePlains", "mutated_extreme_hills": "extremeHills", "mutated_forest": "forest",
    "mutated_ice_flats": "icePlains", "mutated_birch_forest": "birchForest", "mutated_redwood_taiga": "megaTaiga",
    "mutated_savanna": "savanna", "mutated_mesa": "mesa"
}>
<#assign _biome = "net.minecraft.world.biome.BiomeGenBase." + ((_biomes[field$biome])!"plains")>
(world.getBiomeGenForCoords((int) (${input$x}), (int) (${input$z})) == ${_biome})
