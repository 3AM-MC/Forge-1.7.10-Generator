<#-- Sets the food saturation level of a player (server side, via the FoodStats field). -->
if (${input$entity} instanceof EntityPlayer) {
	cpw.mods.fml.relauncher.ReflectionHelper.setPrivateValue(net.minecraft.util.FoodStats.class, ((EntityPlayer) ${input$entity}).getFoodStats(), Float.valueOf((float) (${input$amount})), new String[] {"foodSaturationLevel", "field_75125_b"});
}
