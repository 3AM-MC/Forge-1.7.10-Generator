<#include "proc_rem_macros.ftl">
<#assign procRemLootTablesClass = package + ".init." + JavaModName + "LootTables">
<#--
  Rolls the loot table with the given name for the given world position and
  runs the action once for every item stack it produces. Forge 1.7.10 has no
  JSON loot table registry and no positional loot context: tables are resolved
  through the generated <JavaModName>LootTables registry and rolled with the
  world's random only (Table.rollStacks honours each pool's roll range, entry
  weights and min/max counts). The x/y/z inputs are therefore accepted for
  compatibility with the modern block but do not change the rolled loot;
  position-dependent loot would be a custom tier 3 behaviour. Nothing happens
  on the client, for a null or unknown table name, or when the table yields no
  stacks. The name may be the full resource location, the path after the
  namespace, or the short name after the last slash.
-->
{
    final String _lootLocation = ${input$location};
    if (world != null && !world.isRemote && _lootLocation != null) {
        <@procRemLootTable "_lootTable" procRemLootTablesClass "_lootLocation"/>
        if (_lootTable != null) {
            java.util.List<ItemStack> _lootStacks = _lootTable.rollStacks(world.rand);
            for (ItemStack itemstackiterator : _lootStacks) {
                ${statement$foreach}
            }
        }
    }
}
