<#-- @formatter:off -->
<#--
  Forge 1.7.10 variable storage helper for MCreator 2026.3.

  Scope mapping:
    global_session    static fields of this class (alive until the JVM stops)
    global_world      per-dimension WorldSavedData (world.perWorldStorage)
    global_map        save-wide WorldSavedData (world.mapStorage, shared by dimensions)
    player_lifetime   in-memory NBT keyed by player UUID (cleared on logout)
    player_persistent NBT stored in player.getEntityData()["PlayerPersisted"],
                      which Forge copies across death and respawn
    local             no helper, declared inside the procedure itself

  Read/write/default snippets live in variables/<type>.yaml and are
  interpreted in this template's data model (generator, var, w, ...).
-->
<#assign hasGlobalSession = w.hasVariablesOfScope("GLOBAL_SESSION")>
<#assign hasGlobalWorld = w.hasVariablesOfScope("GLOBAL_WORLD")>
<#assign hasGlobalMap = w.hasVariablesOfScope("GLOBAL_MAP")>
<#assign hasPlayerLifetime = w.hasVariablesOfScope("PLAYER_LIFETIME")>
<#assign hasPlayerPersistent = w.hasVariablesOfScope("PLAYER_PERSISTENT")>
<#assign needsItemStack = false>
<#assign needsBlockState = false>
<#assign needsVector = false>
<#list variables as var>
    <#if var.getScope().name() != "GLOBAL_SESSION">
        <#if var.getType().getName() == "itemstack"><#assign needsItemStack = true></#if>
        <#if var.getType().getName() == "blockstate"><#assign needsBlockState = true></#if>
        <#if var.getType().getName() == "vector"><#assign needsVector = true></#if>
    </#if>
</#list>
package ${package}.util;

import java.util.HashMap;
import java.util.Map;
import java.util.UUID;
import net.minecraft.block.Block;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.init.Blocks;
import net.minecraft.item.ItemStack;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.util.Vec3;
import net.minecraft.world.World;
import net.minecraft.world.WorldSavedData;
import net.minecraftforge.common.util.ForgeDirection;

public final class ${JavaModName}Variables {

    private ${JavaModName}Variables() {
    }

    <#if hasGlobalSession>
    <#list variables as var>
        <#if var.getScope().name() == "GLOBAL_SESSION">
    <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_SESSION") as _scopeKey, _scopeCode><#if _scopeKey == "init"><@_scopeCode?interpret/>${"\n"}</#if></#list>
        </#if>
    </#list>
    </#if>

    <#if needsItemStack>
    public static ItemStack readItemStack(NBTTagCompound nbt, String key) {
        if (!nbt.hasKey(key)) {
            return null;
        }
        NBTTagCompound tag = nbt.getCompoundTag(key);
        if (tag == null || tag.hasNoTags()) {
            return null;
        }
        return ItemStack.loadItemStackFromNBT(tag);
    }

    public static void writeItemStack(NBTTagCompound nbt, String key, ItemStack stack) {
        if (stack == null) {
            nbt.removeTag(key);
        } else {
            nbt.setTag(key, stack.writeToNBT(new NBTTagCompound()));
        }
    }

    </#if>
    <#if needsBlockState>
    public static MCBlockState readBlockState(NBTTagCompound nbt, String key) {
        if (!nbt.hasKey(key)) {
            return new MCBlockState(Blocks.air, 0);
        }
        Block block = Block.getBlockById(nbt.getInteger(key));
        if (block == null) {
            block = Blocks.air;
        }
        int meta = nbt.hasKey(key + "_meta") ? nbt.getInteger(key + "_meta") : 0;
        return new MCBlockState(block, meta);
    }

    public static void writeBlockState(NBTTagCompound nbt, String key, MCBlockState state) {
        if (state == null || state.getBlock() == null) {
            nbt.removeTag(key);
            nbt.removeTag(key + "_meta");
            return;
        }
        nbt.setInteger(key, Block.getIdFromBlock(state.getBlock()));
        nbt.setInteger(key + "_meta", state.getMeta());
    }

    </#if>
    <#if needsVector>
    public static Vec3 readVector(NBTTagCompound nbt, String key) {
        if (!nbt.hasKey(key + "_x")) {
            return Vec3.createVectorHelper(0, 0, 0);
        }
        return Vec3.createVectorHelper(nbt.getDouble(key + "_x"), nbt.getDouble(key + "_y"), nbt.getDouble(key + "_z"));
    }

    public static void writeVector(NBTTagCompound nbt, String key, Vec3 value) {
        if (value == null) {
            nbt.removeTag(key + "_x");
            nbt.removeTag(key + "_y");
            nbt.removeTag(key + "_z");
            return;
        }
        nbt.setDouble(key + "_x", value.xCoord);
        nbt.setDouble(key + "_y", value.yCoord);
        nbt.setDouble(key + "_z", value.zCoord);
    }

    </#if>
    <#if hasPlayerPersistent>
    public static NBTTagCompound getPlayerPersistent(Entity entity) {
        if (!(entity instanceof EntityPlayer)) {
            return new NBTTagCompound();
        }
        EntityPlayer player = (EntityPlayer) entity;
        NBTTagCompound root = player.getEntityData();
        NBTTagCompound persisted = root.getCompoundTag("PlayerPersisted");
        if (!root.hasKey("PlayerPersisted")) {
            root.setTag("PlayerPersisted", persisted);
        }
        NBTTagCompound nbt = persisted.getCompoundTag("${modid}_playervars");
        if (!persisted.hasKey("${modid}_playervars")) {
            persisted.setTag("${modid}_playervars", nbt);
        }
        <#list variables as var>
        <#if var.getScope().name() == "PLAYER_PERSISTENT">
        if (!nbt.hasKey("${var.getName()}")) {
            <#list var.getType().getScopeDefinition(generator.getWorkspace(), "PLAYER_PERSISTENT") as _scopeKey, _scopeCode><#if _scopeKey == "default"><@_scopeCode?interpret/>${"\n"}</#if></#list>
        }
        </#if>
        </#list>
        return nbt;
    }

    </#if>
    <#if hasPlayerLifetime>
    private static final Map<UUID, NBTTagCompound> PLAYER_LIFETIME = new HashMap<UUID, NBTTagCompound>();

    public static final class PlayerLifetimeHandler {
        @cpw.mods.fml.common.eventhandler.SubscribeEvent
        public void onPlayerLoggedOut(cpw.mods.fml.common.gameevent.PlayerEvent.PlayerLoggedOutEvent event) {
            PLAYER_LIFETIME.remove(event.player.getUniqueID());
        }
    }

    static {
        cpw.mods.fml.common.FMLCommonHandler.instance().bus().register(new PlayerLifetimeHandler());
    }

    public static NBTTagCompound getPlayerLifetime(Entity entity) {
        if (!(entity instanceof EntityPlayer)) {
            return new NBTTagCompound();
        }
        EntityPlayer player = (EntityPlayer) entity;
        UUID id = player.getUniqueID();
        NBTTagCompound nbt = PLAYER_LIFETIME.get(id);
        if (nbt == null) {
            nbt = new NBTTagCompound();
            <#list variables as var>
            <#if var.getScope().name() == "PLAYER_LIFETIME">
            if (!nbt.hasKey("${var.getName()}")) {
                <#list var.getType().getScopeDefinition(generator.getWorkspace(), "PLAYER_LIFETIME") as _scopeKey, _scopeCode><#if _scopeKey == "default"><@_scopeCode?interpret/>${"\n"}</#if></#list>
            }
            </#if>
            </#list>
            PLAYER_LIFETIME.put(id, nbt);
        }
        return nbt;
    }

    </#if>
    <#if hasGlobalWorld>
    public static class GlobalWorld extends WorldSavedData {

        public static final String DATA_NAME = "${modid}_worldvars";
        private static GlobalWorld clientSide;

        <#list variables as var>
        <#if var.getScope().name() == "GLOBAL_WORLD">
        <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_WORLD") as _scopeKey, _scopeCode><#if _scopeKey == "init"><@_scopeCode?interpret/>${"\n"}</#if></#list>
        </#if>
        </#list>

        public GlobalWorld(String name) {
            super(name);
        }

        @Override
        public void readFromNBT(NBTTagCompound nbt) {
            <#list variables as var>
            <#if var.getScope().name() == "GLOBAL_WORLD">
            if (nbt.hasKey("${var.getName()}")) {
                <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_WORLD") as _scopeKey, _scopeCode><#if _scopeKey == "read"><@_scopeCode?interpret/>${"\n"}</#if></#list>
            }
            </#if>
            </#list>
        }

        @Override
        public void writeToNBT(NBTTagCompound nbt) {
            <#list variables as var>
            <#if var.getScope().name() == "GLOBAL_WORLD">
            <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_WORLD") as _scopeKey, _scopeCode><#if _scopeKey == "write"><@_scopeCode?interpret/>${"\n"}</#if></#list>
            </#if>
            </#list>
        }

        public void markSyncDirty() {
            this.markDirty();
        }

        public static GlobalWorld get(World world) {
            GlobalWorld data = null;
            if (world != null && world.perWorldStorage != null) {
                data = (GlobalWorld) world.perWorldStorage.loadData(GlobalWorld.class, DATA_NAME);
            }
            if (data == null) {
                data = clientSide;
            }
            if (data == null) {
                data = new GlobalWorld(DATA_NAME);
                if (world != null && world.perWorldStorage != null) {
                    world.perWorldStorage.setData(DATA_NAME, data);
                } else {
                    clientSide = data;
                }
            }
            return data;
        }
    }

    </#if>
    <#if hasGlobalMap>
    public static class GlobalMap extends WorldSavedData {

        public static final String DATA_NAME = "${modid}_mapvars";
        private static GlobalMap clientSide;

        <#list variables as var>
        <#if var.getScope().name() == "GLOBAL_MAP">
        <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_MAP") as _scopeKey, _scopeCode><#if _scopeKey == "init"><@_scopeCode?interpret/>${"\n"}</#if></#list>
        </#if>
        </#list>

        public GlobalMap(String name) {
            super(name);
        }

        @Override
        public void readFromNBT(NBTTagCompound nbt) {
            <#list variables as var>
            <#if var.getScope().name() == "GLOBAL_MAP">
            if (nbt.hasKey("${var.getName()}")) {
                <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_MAP") as _scopeKey, _scopeCode><#if _scopeKey == "read"><@_scopeCode?interpret/>${"\n"}</#if></#list>
            }
            </#if>
            </#list>
        }

        @Override
        public void writeToNBT(NBTTagCompound nbt) {
            <#list variables as var>
            <#if var.getScope().name() == "GLOBAL_MAP">
            <#list var.getType().getScopeDefinition(generator.getWorkspace(), "GLOBAL_MAP") as _scopeKey, _scopeCode><#if _scopeKey == "write"><@_scopeCode?interpret/>${"\n"}</#if></#list>
            </#if>
            </#list>
        }

        public void markSyncDirty() {
            this.markDirty();
        }

        public static GlobalMap get(World world) {
            GlobalMap data = null;
            if (world != null && world.mapStorage != null) {
                data = (GlobalMap) world.mapStorage.loadData(GlobalMap.class, DATA_NAME);
            }
            if (data == null) {
                data = clientSide;
            }
            if (data == null) {
                data = new GlobalMap(DATA_NAME);
                if (world != null && world.mapStorage != null) {
                    world.mapStorage.setData(DATA_NAME, data);
                } else {
                    clientSide = data;
                }
            }
            return data;
        }
    }

    </#if>
}
<#-- @formatter:on -->
