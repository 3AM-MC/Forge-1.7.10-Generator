<#-- @formatter:off -->
<#include "/procedures.java.ftl">
<#--
  Forge 1.7.10 special entity (boat-like rideable entity).

  1.7.10 only has the classic wooden EntityBoat: there is no boat type, no
  chest boat inventory and no raft. All entityType values (Boat, ChestBoat,
  Raft, ChestRaft) therefore generate this EntityBoat subclass with the
  element's own item and texture; chest storage is not generated on 1.7.10
  and is reported as a known limitation.

  EntityBoat break handling calls func_145778_a(Items.boat, 1, 0.0F) when the
  boat is destroyed; overriding it swaps the vanilla boat drop for the
  element's own item. Crashing the boat on land is handled inside
  EntityBoat.onUpdate() and still drops vanilla planks and sticks.

  interactFirst(EntityPlayer) is inherited from EntityBoat and mounts the
  player; onTickUpdate runs every tick and onPlayerCollidesWith runs when a
  player collides with the boat.
-->
package ${package}.entity;

<#if hasProcedure(data.onTickUpdate) || hasProcedure(data.onPlayerCollidesWith)>
import ${package}.procedures.*;
</#if>

import net.minecraft.entity.Entity;
import net.minecraft.entity.item.EntityBoat;
import net.minecraft.entity.item.EntityItem;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.world.World;

import cpw.mods.fml.common.registry.GameRegistry;

public class ${name}Entity extends EntityBoat {

    public ${name}Entity(World world) {
        super(world);
    }

    public ${name}Entity(World world, double x, double y, double z) {
        super(world, x, y, z);
    }

    @Override
    public EntityItem func_145778_a(Item itemIn, int size, float offset) {
        if (itemIn == Items.boat) {
            Item ownItem = GameRegistry.findItem("${modid}", "${registryname}");
            if (ownItem != null) {
                return super.func_145778_a(ownItem, size, offset);
            }
        }
        return super.func_145778_a(itemIn, size, offset);
    }

    <#if hasProcedure(data.onTickUpdate)>
    @Override
    public void onUpdate() {
        super.onUpdate();
        <@procedureCode data.onTickUpdate, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "world": "this.worldObj"
        }/>
    }
    </#if>

    <#if hasProcedure(data.onPlayerCollidesWith)>
    @Override
    public void onCollideWithPlayer(EntityPlayer player) {
        super.onCollideWithPlayer(player);
        <@procedureCode data.onPlayerCollidesWith, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "player",
            "world": "this.worldObj"
        }/>
    }
    </#if>

}
<#-- @formatter:on -->
