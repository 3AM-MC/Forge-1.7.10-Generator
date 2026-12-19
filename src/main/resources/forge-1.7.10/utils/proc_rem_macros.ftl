<#--
  Shared helpers for the proc-rem procedure blocks (loot table iteration over
  the generated <JavaModName>LootTables registry).
-->

<#--
  procRemLootTable: writes the statements that resolve a generated loot table
  into a local variable. The name is matched case-insensitively against:
    1. the full resource location ("mymod:chests/simple_dungeon"),
    2. the path after the namespace ("chests/simple_dungeon"),
    3. the short name after the last slash ("simple_dungeon").
  This forgiving lookup lets a procedure use the same table name as on modern
  generators (for example the default "minecraft:chests/spawn_bonus_chest")
  even though a Forge 1.7.10 mod registers its tables under its own mod id and
  has no vanilla chest table registry. The variable stays null for a null or
  unknown name, so callers simply skip the loop in that case.

  tableClass: fully qualified name of the generated <JavaModName>LootTables class.
  location:   Java expression of type String (evaluated once into varName's lookup).
  varName:    name of the local variable to declare; must be a valid Java identifier.
  The caller is expected to invoke this inside its own block scope so the helper
  locals (_lootPath, _lootColon, _lootSlash) never clash with other code. The
  macro relies on the public static API: <tableClass>.getTable(String) and the
  nested public static class <tableClass>.Table.
-->
<#macro procRemLootTable varName tableClass location>
${tableClass}.Table ${varName} = ${tableClass}.getTable(${location});
if (${varName} == null && ${location} != null) {
    String _lootPath = (${location}).trim();
    int _lootColon = _lootPath.indexOf(':');
    if (_lootColon >= 0) {
        _lootPath = _lootPath.substring(_lootColon + 1);
    }
    ${varName} = ${tableClass}.getTable(_lootPath);
    if (${varName} == null) {
        int _lootSlash = _lootPath.lastIndexOf('/');
        if (_lootSlash >= 0) {
            ${varName} = ${tableClass}.getTable(_lootPath.substring(_lootSlash + 1));
        }
    }
}
</#macro>
