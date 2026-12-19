<#include "proc_rem_macros.ftl">
<#assign procRemLootTablesClass = package + ".init." + JavaModName + "LootTables">
<#--
  Rolls the loot table with the given name using the random of the entity's
  world and runs the action once for every item stack it produces. Forge 1.7.10
  has no JSON loot table registry and no entity/damage/luck loot context: the
  table is resolved through the generated <JavaModName>LootTables registry and
  rolled with the entity's world random only (Table.rollStacks honours each
  pool's roll range, entry weights and min/max counts). The entity therefore
  only supplies the server-side world and its random; any entity is accepted.
  Nothing happens for a null entity, on the client, for a null or unknown table
  name, or when the table yields no stacks. The name may be the full resource
  location, the path after the namespace, or the short name after the last slash.
-->
{
    final Entity _lootEntity = ${input$entity};
    final String _lootLocation = ${input$location};
    if (_lootEntity != null && _lootEntity.worldObj != null && !_lootEntity.worldObj.isRemote && _lootLocation != null) {
        <@procRemLootTable "_lootTable" procRemLootTablesClass "_lootLocation"/>
        if (_lootTable != null) {
            java.util.List<ItemStack> _lootStacks = _lootTable.rollStacks(_lootEntity.worldObj.rand);
            for (ItemStack itemstackiterator : _lootStacks) {
                ${statement$foreach}
            }
        }
    }
}
