<#-- Sets a boolean game rule. Rules that do not exist in this version are ignored. -->
<#assign _rules = {
    "COMMAND_BLOCK_OUTPUT": "commandBlockOutput", "DO_DAYLIGHT_CYCLE": "doDaylightCycle",
    "DO_MOB_LOOT": "doMobLoot", "DO_MOB_SPAWNING": "doMobSpawning", "DO_TILE_DROPS": "doTileDrops",
    "KEEP_INVENTORY": "keepInventory", "MOB_GRIEFING": "mobGriefing", "NATURAL_REGENERATION": "naturalRegeneration"
}>
<#assign _rule = ((_rules[field$gamerulesboolean])!"")>
if (!world.isRemote && !"".equals("${_rule}")) {
    world.getGameRules().setOrCreateGameRule("${_rule}", String.valueOf(${input$gameruleValue}));
}
