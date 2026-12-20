<#-- @formatter:off -->
<#--
  Forge 1.7.10 recipe registration.

  Forge 1.7.10 has no JSON recipes and no recipe registry: every recipe is
  registered in preInit through GameRegistry, which fills the vanilla crafting
  manager and furnace recipe list. Supported recipeType mappings:

    Crafting         shaped or shapeless crafting recipe
    Smelting         furnace smelting recipe
    Blasting         furnace smelting recipe (1.7.10 has no blast furnace)
    Smoking          furnace smelting recipe (1.7.10 has no smoker)
    Campfire cooking furnace smelting recipe (1.7.10 has no campfire)
    Stone cutting    shapeless crafting recipe (1.7.10 has no stonecutter)
    Smithing         shapeless crafting recipe (1.7.10 has no smithing table)
    Brewing          skipped; 1.7.10 has no data driven brewing recipe registry

  Furnace recipes always take 200 ticks in 1.7.10, so cookingTime is hidden in
  the definition; recipe groups and recipe book categories do not exist either.
  Ingredients that reference a tag ("TAG:...") are registered through Forge's
  Ore Dictionary and emitted as ShapedOreRecipe / ShapelessOreRecipe, so tags
  from the workspace (and common vanilla/forge tags) work on 1.7.10 as well.
  A recipe whose output or ingredients cannot be resolved is skipped and
  leaves a comment instead of emitting broken Java.
-->
<#include "/plant/plantitems.ftl">
<#include "/tags.ftl">

<#--
  Returns the Java expression for a crafting ingredient: an ItemStack for
  regular items, or a quoted Ore Dictionary name for tag ingredients.
-->
<#function recipeIngredientCode item>
    <#if !plantItemUsable(item)>
        <#return "">
    </#if>
    <#assign raw = plantItemRaw(item)>
    <#if raw?starts_with("TAG:")>
        <#assign oreName = tagOreNameFor(generator.getWorkspace(), raw, "ITEMS")>
        <#if oreName?has_content>
            <#return "\"" + oreName + "\"">
        </#if>
        <#return "">
    </#if>
    <#return plantItemStackCode(item, 1)>
</#function>

<#--
  Emits one furnace smelting registration for a recipe that belongs to a
  cooking station which does not exist in Forge 1.7.10.
-->
<#macro furnaceSmelting typeLabel inputStack returnStack outputCount xpText recipeName>
    <#assign inputRaw = plantItemRaw(inputStack)>
    <#assign inputCode = plantItemStackCode(inputStack, 1)>
    <#assign outputCode = plantItemStackCode(returnStack, outputCount)>
    <#if inputRaw?starts_with("TAG:") && outputCode?has_content>
        <#assign inputOreName = tagOreNameFor(generator.getWorkspace(), inputRaw, "ITEMS")>
        <#if inputOreName?has_content>
        // ${typeLabel} recipe registered as a furnace smelting recipe through the Ore Dictionary: ${recipeName}
        for (ItemStack _tagInput : ${package}.init.${JavaModName}OreDictionary.getOres("${inputOreName}")) {
            if (_tagInput != null && _tagInput.getItem() != null) {
                GameRegistry.addSmelting(_tagInput, ${outputCode}, ${xpText}f);
            }
        }
        <#else>
        // Skipped ${typeLabel} recipe ${recipeName}: its input or output is not available on Forge 1.7.10.
        </#if>
    <#elseif inputCode?has_content && outputCode?has_content>
        // ${typeLabel} recipe registered as a furnace smelting recipe: ${recipeName}
        GameRegistry.addSmelting(${inputCode}, ${outputCode}, ${xpText}f);
    <#else>
        // Skipped ${typeLabel} recipe ${recipeName}: its input or output is not available on Forge 1.7.10.
    </#if>
</#macro>

package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;

public class ${JavaModName}Recipes {

    public static void init() {
<#list types.recipes as recipe>
    <#assign recipeType = (recipe.recipeType!"")>
    <#assign outputCount = (recipe.recipeRetstackSize!1)>
    <#if outputCount lt 1>
        <#assign outputCount = 1>
    </#if>
    <#assign xpText = (recipe.xpReward!0.0)?c>
    <#assign recipeName = recipe.getModElement().getRegistryName()>

    <#if recipeType == "Crafting">
        <#assign outputCode = plantItemStackCode((recipe.recipeReturnStack)! "", outputCount)>
        <#assign shapeless = (recipe.recipeShapeless)!false>
        <#assign slots = (recipe.recipeSlots)![]>
        <#if shapeless>
            <#-- Shapeless crafting: every non-empty slot becomes one ItemStack argument. -->
            <#assign inputs = []>
            <#assign shapelessUsesOre = false>
            <#assign shapelessValid = true>
            <#list slots as slot>
                <#if slot?? && plantItemUsable(slot)>
                    <#assign slotCode = recipeIngredientCode(slot)>
                    <#if slotCode?has_content>
                        <#assign inputs = inputs + [slotCode]>
                        <#if plantItemRaw(slot)?starts_with("TAG:")>
                            <#assign shapelessUsesOre = true>
                        </#if>
                    <#else>
                        <#assign shapelessValid = false>
                    </#if>
                </#if>
            </#list>
            <#if outputCode?has_content && shapelessValid && inputs?has_content>
        // Shapeless crafting recipe: ${recipeName}
        <#if shapelessUsesOre>
        GameRegistry.addRecipe(new net.minecraftforge.oredict.ShapelessOreRecipe(${outputCode}, <#list inputs as input>${input}<#if input_has_next>, </#if></#list>));
        <#else>
        GameRegistry.addShapelessRecipe(${outputCode}, <#list inputs as input>${input}<#if input_has_next>, </#if></#list>);
        </#if>
            <#else>
        // Skipped shapeless crafting recipe ${recipeName}: its output or one of its ingredients is not available on Forge 1.7.10.
            </#if>
        <#else>
            <#--
              Shaped crafting: trim the 3x3 grid to the bounding box of the used
              cells, assign a letter to every distinct ingredient in row-major
              order and pass rows followed by 'letter', ItemStack pairs.
            -->
            <#assign shapedValid = true>
            <#if slots?size lt 9>
                <#assign shapedValid = false>
            </#if>
            <#assign keyChars = ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z"]>
            <#assign keyRaws = []>
            <#assign keyCodes = []>
            <#assign cellChars = []>
            <#if shapedValid>
                <#list 0..8 as cell>
                    <#assign cellChar = "">
                    <#if cell lt slots?size>
                        <#-- Index access on a list with null entries yields a missing value; default it first. -->
                        <#assign slot = (slots[cell])!"">
                        <#if (slot?is_hash || slot?is_string) && plantItemUsable(slot)>
                            <#assign slotCode = recipeIngredientCode(slot)>
                            <#if slotCode?has_content>
                                <#assign raw = plantItemRaw(slot)>
                                <#assign keyIndex = keyRaws?seq_index_of(raw)>
                                <#if keyIndex lt 0>
                                    <#assign keyIndex = keyRaws?size>
                                    <#assign keyRaws = keyRaws + [raw]>
                                    <#assign keyCodes = keyCodes + [slotCode]>
                                </#if>
                                <#if keyIndex lt keyChars?size>
                                    <#assign cellChar = keyChars[keyIndex]>
                                <#else>
                                    <#assign shapedValid = false>
                                </#if>
                            <#else>
                                <#assign shapedValid = false>
                            </#if>
                        </#if>
                    </#if>
                    <#assign cellChars = cellChars + [cellChar]>
                </#list>
            </#if>
            <#assign minRow = 3>
            <#assign maxRow = -1>
            <#assign minCol = 3>
            <#assign maxCol = -1>
            <#if shapedValid>
                <#list 0..8 as cell>
                    <#if (cellChars[cell])?has_content>
                        <#assign rowIndex = (cell / 3)?int>
                        <#assign colIndex = (cell % 3)?int>
                        <#if rowIndex lt minRow>
                            <#assign minRow = rowIndex>
                        </#if>
                        <#if rowIndex gt maxRow>
                            <#assign maxRow = rowIndex>
                        </#if>
                        <#if colIndex lt minCol>
                            <#assign minCol = colIndex>
                        </#if>
                        <#if colIndex gt maxCol>
                            <#assign maxCol = colIndex>
                        </#if>
                    </#if>
                </#list>
            </#if>
            <#assign rowStrings = []>
            <#if shapedValid && maxRow gte 0>
                <#list minRow..maxRow as rowIndex>
                    <#assign rowStr = "">
                    <#list minCol..maxCol as colIndex>
                        <#assign cellChar = cellChars[rowIndex * 3 + colIndex]>
                        <#if cellChar?has_content>
                            <#assign rowStr = rowStr + cellChar>
                        <#else>
                            <#assign rowStr = rowStr + " ">
                        </#if>
                    </#list>
                    <#assign rowStrings = rowStrings + [rowStr]>
                </#list>
            </#if>
            <#if outputCode?has_content && shapedValid && rowStrings?has_content>
        <#assign shapedUsesOre = false>
        <#list keyRaws as keyRaw>
            <#if keyRaw?starts_with("TAG:")>
                <#assign shapedUsesOre = true>
            </#if>
        </#list>
        // Shaped crafting recipe: ${recipeName}
        <#if shapedUsesOre>
        GameRegistry.addRecipe(new net.minecraftforge.oredict.ShapedOreRecipe(${outputCode}, <#list rowStrings as row>"${row}"<#if row_has_next>, </#if></#list>, <#list 0..(keyCodes?size - 1) as keyIndex>'${keyChars[keyIndex]}', ${keyCodes[keyIndex]}<#if keyIndex_has_next>, </#if></#list>));
        <#else>
        GameRegistry.addRecipe(${outputCode}, <#list rowStrings as row>"${row}"<#if row_has_next>, </#if></#list>, <#list 0..(keyCodes?size - 1) as keyIndex>'${keyChars[keyIndex]}', ${keyCodes[keyIndex]}<#if keyIndex_has_next>, </#if></#list>);
        </#if>
            <#else>
        // Skipped shaped crafting recipe ${recipeName}: its output or one of its ingredients is not available on Forge 1.7.10.
            </#if>
        </#if>
    <#elseif recipeType == "Smelting">
        <#assign smeltingInput = (recipe.smeltingInputStack)!"" >
        <#assign smeltingOutput = (recipe.smeltingReturnStack)!"" >
        <@furnaceSmelting typeLabel="Smelting" inputStack=smeltingInput returnStack=smeltingOutput outputCount=outputCount xpText=xpText recipeName=recipeName />
    <#elseif recipeType == "Blasting">
        <#assign blastingInput = (recipe.blastingInputStack)!"" >
        <#assign blastingOutput = (recipe.blastingReturnStack)!"" >
        <@furnaceSmelting typeLabel="Blasting" inputStack=blastingInput returnStack=blastingOutput outputCount=outputCount xpText=xpText recipeName=recipeName />
    <#elseif recipeType == "Smoking">
        <#assign smokingInput = (recipe.smokingInputStack)!"" >
        <#assign smokingOutput = (recipe.smokingReturnStack)!"" >
        <@furnaceSmelting typeLabel="Smoking" inputStack=smokingInput returnStack=smokingOutput outputCount=outputCount xpText=xpText recipeName=recipeName />
    <#elseif recipeType == "Campfire cooking">
        <#assign campfireInput = (recipe.campfireCookingInputStack)!"" >
        <#assign campfireOutput = (recipe.campfireCookingReturnStack)!"" >
        <@furnaceSmelting typeLabel="Campfire cooking" inputStack=campfireInput returnStack=campfireOutput outputCount=outputCount xpText=xpText recipeName=recipeName />
    <#elseif recipeType == "Stone cutting">
        <#assign stoneCuttingInputItem = (recipe.stoneCuttingInputStack)! "">
        <#assign stoneCuttingInput = recipeIngredientCode(stoneCuttingInputItem)>
        <#assign stoneCuttingUsesOre = plantItemRaw(stoneCuttingInputItem)?starts_with("TAG:")>
        <#assign stoneCuttingOutput = plantItemStackCode((recipe.stoneCuttingReturnStack)! "", outputCount)>
        <#if stoneCuttingInput?has_content && stoneCuttingOutput?has_content>
        // Stone cutting recipe registered as a shapeless crafting recipe (Forge 1.7.10 has no stonecutter): ${recipeName}
        <#if stoneCuttingUsesOre>
        GameRegistry.addRecipe(new net.minecraftforge.oredict.ShapelessOreRecipe(${stoneCuttingOutput}, ${stoneCuttingInput}));
        <#else>
        GameRegistry.addShapelessRecipe(${stoneCuttingOutput}, ${stoneCuttingInput});
        </#if>
        <#else>
        // Skipped stone cutting recipe ${recipeName}: its input or output is not available on Forge 1.7.10.
        </#if>
    <#elseif recipeType == "Smithing">
        <#assign smithingInputItem = (recipe.smithingInputStack)! "">
        <#assign smithingAdditionItem = (recipe.smithingInputAdditionStack)! "">
        <#assign smithingInput = recipeIngredientCode(smithingInputItem)>
        <#assign smithingAddition = recipeIngredientCode(smithingAdditionItem)>
        <#assign smithingUsesOre = plantItemRaw(smithingInputItem)?starts_with("TAG:") || plantItemRaw(smithingAdditionItem)?starts_with("TAG:")>
        <#assign smithingOutput = plantItemStackCode((recipe.smithingReturnStack)! "", outputCount)>
        <#assign smithingTemplate = "">
        <#assign smithingValid = true>
        <#if (recipe.smithingInputTemplateStack)?? && plantItemUsable((recipe.smithingInputTemplateStack)! "")>
            <#assign smithingTemplate = recipeIngredientCode((recipe.smithingInputTemplateStack)! "")>
            <#if !smithingTemplate?has_content>
                <#assign smithingValid = false>
            </#if>
            <#if plantItemRaw((recipe.smithingInputTemplateStack)! "")?starts_with("TAG:")>
                <#assign smithingUsesOre = true>
            </#if>
        </#if>
        <#if smithingValid && smithingInput?has_content && smithingAddition?has_content && smithingOutput?has_content>
        // Smithing recipe registered as a shapeless crafting recipe (Forge 1.7.10 has no smithing table): ${recipeName}
        <#if smithingUsesOre>
        GameRegistry.addRecipe(new net.minecraftforge.oredict.ShapelessOreRecipe(${smithingOutput}, ${smithingInput}, ${smithingAddition}<#if smithingTemplate?has_content>, ${smithingTemplate}</#if>));
        <#else>
        GameRegistry.addShapelessRecipe(${smithingOutput}, ${smithingInput}, ${smithingAddition}<#if smithingTemplate?has_content>, ${smithingTemplate}</#if>);
        </#if>
        <#else>
        // Skipped smithing recipe ${recipeName}: its input, addition, template or output is not available on Forge 1.7.10.
        </#if>
    <#elseif recipeType == "Brewing">
        // Brewing recipe ${recipeName} was skipped: Forge 1.7.10 has no data driven brewing recipe registry.
    <#else>
        // Recipe ${recipeName} was skipped: recipe type "${recipeType}" is not supported on Forge 1.7.10.
    </#if>
</#list>
    }
}
<#-- @formatter:on -->
