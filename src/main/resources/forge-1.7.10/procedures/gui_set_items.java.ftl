<#include "/mcitems.ftl">
<#-- Replaces the content of one slot of the GUI container the player currently has open. -->
if (${input$entity} instanceof net.minecraft.entity.player.EntityPlayerMP) {
    net.minecraft.inventory.Container current = ((net.minecraft.entity.player.EntityPlayerMP) ${input$entity}).openContainer;
    if (current instanceof java.util.function.Supplier) {
        Object inventory = ((java.util.function.Supplier) current).get();
        if (inventory instanceof java.util.Map) {
            net.minecraft.inventory.Slot slot = (net.minecraft.inventory.Slot) ((java.util.Map) inventory).get((int) (${input$slotid}));
            if (slot != null) {
                int amount = (int) (${input$amount});
                if (amount <= 0) {
                    slot.putStack(null);
                } else {
                    ItemStack stack = ${mappedMCItemToItemStackCode(input$item, 1)}.copy();
                    stack.stackSize = amount;
                    slot.putStack(stack);
                }
                current.detectAndSendChanges();
            }
        }
    }
}
