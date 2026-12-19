<#-- Item stack in one slot of the GUI container the player currently has open, or no item. -->
/*@ItemStack*/(new Object() {
    public ItemStack getItemStack(int sltid) {
        if (${input$entity} instanceof net.minecraft.entity.player.EntityPlayerMP) {
            net.minecraft.inventory.Container current = ((net.minecraft.entity.player.EntityPlayerMP) ${input$entity}).openContainer;
            if (current instanceof java.util.function.Supplier) {
                Object inventory = ((java.util.function.Supplier) current).get();
                if (inventory instanceof java.util.Map) {
                    net.minecraft.inventory.Slot slot = (net.minecraft.inventory.Slot) ((java.util.Map) inventory).get(sltid);
                    if (slot != null && slot.getStack() != null) {
                        return slot.getStack();
                    }
                }
            }
        }
        return null;
    }
}.getItemStack((int) (${input$slotid})))
