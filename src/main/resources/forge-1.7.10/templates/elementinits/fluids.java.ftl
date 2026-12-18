<#-- @formatter:off -->
<#--
  Forge 1.7.10 fluid registration.

  Forge 1.7.10 has no fluid registry event and no fluid JSON files: the Fluid
  instance, its BlockFluidClassic block and the optional bucket item are created
  and registered here during preInit. FluidRegistry.registerFluid has to run
  before the BlockFluidClassic is constructed, because its constructor creates
  a FluidStack and Forge rejects stacks for unregistered fluids. Registration
  therefore happens in the static initializer in declaration order, while the
  block and bucket instance creation moves into the same static block after
  registration. GameRegistry registration stays in init(), which has to run
  after the creative tabs are loaded because bucket items may refer to custom
  tabs.
-->
package ${package}.init;

import cpw.mods.fml.common.eventhandler.Event;
import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.block.Block;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.util.MovingObjectPosition;
import net.minecraft.world.World;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.event.entity.player.FillBucketEvent;
import net.minecraftforge.fluids.Fluid;
import net.minecraftforge.fluids.FluidContainerRegistry;
import net.minecraftforge.fluids.FluidRegistry;
import net.minecraftforge.fluids.FluidStack;

public class ${JavaModName}Fluids {

    <#assign hasBucket = false>
    <#list types.fluids as fluid>
    <#if fluid.generateBucket>
    <#assign hasBucket = true>
    </#if>
    </#list>

    <#list types.fluids as fluid>
    public static final Fluid ${fluid.getModElement().getRegistryNameUpper()} = new ${package}.fluid.${fluid.getModElement().getName()}Fluid();
    </#list>

    <#list types.fluids as fluid>
    public static final Block ${fluid.getModElement().getRegistryNameUpper()}_BLOCK;
    </#list>

    <#list types.fluids as fluid>
    <#if fluid.generateBucket>
    public static final Item ${fluid.getModElement().getRegistryNameUpper()}_BUCKET;
    </#if>
    </#list>

    static {
        <#list types.fluids as fluid>
        FluidRegistry.registerFluid(${fluid.getModElement().getRegistryNameUpper()});
        ${fluid.getModElement().getRegistryNameUpper()}_BLOCK = new ${package}.block.${fluid.getModElement().getName()}Block();
        <#if fluid.generateBucket>
        ${fluid.getModElement().getRegistryNameUpper()}_BUCKET = new ${package}.item.${fluid.getModElement().getName()}Bucket(${fluid.getModElement().getRegistryNameUpper()}_BLOCK);
        </#if>
        </#list>
    }

    public static void init() {
        <#list types.fluids as fluid>
        GameRegistry.registerBlock(${fluid.getModElement().getRegistryNameUpper()}_BLOCK, "${fluid.getModElement().getRegistryName()}");
        <#if fluid.generateBucket>
        GameRegistry.registerItem(${fluid.getModElement().getRegistryNameUpper()}_BUCKET, "${fluid.getModElement().getRegistryName()}_bucket");
        FluidContainerRegistry.registerFluidContainer(new FluidStack(${fluid.getModElement().getRegistryNameUpper()}, FluidContainerRegistry.BUCKET_VOLUME),
                new ItemStack(${fluid.getModElement().getRegistryNameUpper()}_BUCKET), new ItemStack(Items.bucket));
        </#if>
        </#list>
        <#if hasBucket>
        MinecraftForge.EVENT_BUS.register(new BucketHandler());
        </#if>
    }

    <#if hasBucket>
    /**
     * Lets a vanilla empty bucket pick up this mod's fluid source blocks.
     * Forge 1.7.10 has no built-in bucket-to-fluid mapping, so filling a bucket
     * in the world is handled through FillBucketEvent.
     */
    public static class BucketHandler {

        @SubscribeEvent
        public void onFillBucket(FillBucketEvent event) {
            if (event.current == null || event.current.getItem() != Items.bucket) {
                return;
            }

            if (event.target == null || event.target.typeOfHit != MovingObjectPosition.MovingObjectType.BLOCK) {
                return;
            }

            World world = event.world;
            int x = event.target.blockX;
            int y = event.target.blockY;
            int z = event.target.blockZ;

            if (world.getBlockMetadata(x, y, z) != 0) {
                return;
            }

            Block block = world.getBlock(x, y, z);
            <#list types.fluids as fluid>
            <#if fluid.generateBucket>

            if (block == ${fluid.getModElement().getRegistryNameUpper()}_BLOCK) {
                world.setBlockToAir(x, y, z);
                event.result = new ItemStack(${fluid.getModElement().getRegistryNameUpper()}_BUCKET);
                event.setResult(Event.Result.ALLOW);
                return;
            }
            </#if>
            </#list>
        }

    }
    </#if>

}
<#-- @formatter:on -->
