<#-- Sets the food saturation level of a player (server side, via the FoodStats field). -->
if (${input$entity} instanceof EntityPlayer) {
	cpw.mods.fml.common.ObfuscationReflectionHelper.setPrivateValue(net.minecraft.util.FoodStats.class, ((EntityPlayer) ${input$entity}).getFoodStats(), Float.valueOf((float) (${input$amount})), "field_75125_b");
}
