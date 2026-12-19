{
	net.minecraft.inventory.IInventory _inv = null;
	if (${input$entity} instanceof EntityPlayer) {
		_inv = ((EntityPlayer) ${input$entity}).inventory;
	} else if (${input$entity} instanceof net.minecraft.entity.item.EntityMinecartContainer) {
		_inv = (net.minecraft.entity.item.EntityMinecartContainer) ${input$entity};
	}
	if (_inv != null) {
		for (int _idx = 0; _idx < _inv.getSizeInventory(); _idx++) {
			ItemStack itemstackiterator = _inv.getStackInSlot(_idx);
			if (itemstackiterator != null) {
				itemstackiterator = itemstackiterator.copy();
				${statement$foreach}
			}
		}
	}
}