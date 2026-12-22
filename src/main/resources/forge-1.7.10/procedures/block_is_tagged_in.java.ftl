<#include "mcitems.ftl">
<#--
  Forge 1.7.10 has no data pack tags. Workspace ITEMS/BLOCKS tags (including
  nested TAG entries and vanilla tags such as minecraft:replaceable) are
  registered into the Ore Dictionary by the generated OreDictionary bridge.
  Resolve the tag at runtime there so block metadata and aliases match the
  same flattened entries used by recipes and tag-random procedures.
-->
<#assign _stateExpr = mappedBlockToBlockStateCode(input$a)>
/*@logic*/(new Object() {
    boolean test(MCBlockState state, String tag) {
        Block block = state == null ? Blocks.air : state.getBlock();
        int meta = state == null ? 0 : state.getMeta();
        // Air has no ItemStack/ItemBlock in 1.7.10, so the Ore Dictionary
        // bridge cannot represent it. It is replaceable in the vanilla tag.
        if (block == Blocks.air && tag != null) {
            String _tag = tag.trim().toLowerCase(java.util.Locale.ENGLISH);
            if (_tag.startsWith("TAG:")) _tag = _tag.substring(4);
            if (_tag.startsWith("#")) _tag = _tag.substring(1);
            if (_tag.equals("minecraft:replaceable") || _tag.equals("replaceable")) {
                return true;
            }
        }
        java.util.List<ItemStack> stacks = ${package}.init.${JavaModName}OreDictionary.getOres(tag);
        for (int i = 0; i < stacks.size(); i++) {
            ItemStack stack = stacks.get(i);
            if (stack == null || stack.getItem() == null) {
                continue;
            }
            Block stackBlock = Block.getBlockFromItem(stack.getItem());
            if (stack.getItem() instanceof net.minecraft.item.ItemBlock) {
                Block itemBlock = ((net.minecraft.item.ItemBlock) stack.getItem()).field_150939_a;
                if (itemBlock != null) {
                    stackBlock = itemBlock;
                }
            }
            if (stackBlock == block && (stack.getItem() instanceof net.minecraft.item.ItemBlock || stack.getItemDamage() == net.minecraftforge.oredict.OreDictionary.WILDCARD_VALUE || stack.getItemDamage() == meta)) {
                return true;
            }
        }
        return false;
    }
}.test(${_stateExpr}, ${input$b}))
