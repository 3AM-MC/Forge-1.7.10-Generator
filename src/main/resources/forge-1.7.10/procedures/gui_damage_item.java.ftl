<#-- Damages the item stack in one slot of the GUI container the player currently has open, consuming it when it breaks. -->
if (${input$entity} instanceof net.minecraft.entity.player.EntityPlayerMP) {
    net.minecraft.inventory.Container current = ((net.minecraft.entity.player.EntityPlayerMP) ${input$entity}).openContainer;
    if (current instanceof java.util.function.Supplier) {
        Object inventory = ((java.util.function.Supplier) current).get();
        if (inventory instanceof java.util.Map) {
            net.minecraft.inventory.Slot slot = (net.minecraft.inventory.Slot) ((java.util.Map) inventory).get((int) (${input$slotid}));
            if (slot != null) {
                ItemStack stack = slot.getStack();
                if (stack != null && stack.stackSize > 0 && stack.isItemStackDamageable()) {
                    if (stack.attemptDamageItem((int) (${input$amount}), new java.util.Random())) {
                        stack.stackSize--;
                        stack.setItemDamage(0);
                    }
                    slot.putStack(stack.stackSize <= 0 ? null : stack);
                    current.detectAndSendChanges();
                }
            }
        }
    }
}
