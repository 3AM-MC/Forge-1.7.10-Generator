<#-- @formatter:off -->
<#--
  Forge 1.7.10 command parameter helper.

  MCreator's command_executed trigger and the 1.12.2-style command parameter
  procedure blocks read the latest command invocation from these fields.
  CommandParameters.SENDER is the ICommandSender that ran the command and
  CommandParameters.VALUES maps argument index ("0", "1", ...) to the raw
  argument text. The generated <name>Command fills them in processCommand,
  after the command_executed procedures already ran.

  getInt/getDouble/getBoolean/getPlayer/getItemStack/getBlock are tolerant
  convenience readers for procedures: they return the supplied fallback (or
  null) when the argument is missing or cannot be parsed.
-->
package ${package}.command;

import java.util.HashMap;
import java.util.Map;

import net.minecraft.block.Block;
import net.minecraft.command.CommandBase;
import net.minecraft.command.ICommandSender;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.init.Blocks;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;

public class CommandParameters {

    /** The sender of the most recent command invocation. */
    public static ICommandSender SENDER;

    /** The raw arguments of the most recent command invocation. */
    public static String[] ARGS = new String[0];

    /** Raw argument text keyed by its zero-based index. */
    public static Map<String, String> VALUES = new HashMap<String, String>();

    private CommandParameters() {
    }

    /** Clears the stored invocation. */
    public static void reset() {
        SENDER = null;
        ARGS = new String[0];
        VALUES.clear();
    }

    /** Returns the raw argument at the given index, or null when absent. */
    public static String get(int index) {
        return VALUES.get(Integer.toString(index));
    }

    /** Returns the raw argument at the given index, or an empty string. */
    public static String getString(int index) {
        String value = get(index);
        return value == null ? "" : value;
    }

    /** Returns the argument as an int, or the fallback when absent/invalid. */
    public static int getInt(int index, int fallback) {
        try {
            return CommandBase.parseInt(SENDER, get(index));
        } catch (Exception e) {
            return fallback;
        }
    }

    /** Returns the argument as a double, or the fallback when absent/invalid. */
    public static double getDouble(int index, double fallback) {
        try {
            return CommandBase.parseDouble(SENDER, get(index));
        } catch (Exception e) {
            return fallback;
        }
    }

    /** Returns the argument as a boolean, or the fallback when absent/invalid. */
    public static boolean getBoolean(int index, boolean fallback) {
        try {
            return CommandBase.parseBoolean(SENDER, get(index));
        } catch (Exception e) {
            return fallback;
        }
    }

    /** Resolves the argument as a player name, or returns null. */
    public static EntityPlayer getPlayer(int index) {
        try {
            return CommandBase.getPlayer(SENDER, get(index));
        } catch (Exception e) {
            return null;
        }
    }

    /** Resolves the argument as an item id, or returns null. */
    public static ItemStack getItemStack(int index) {
        try {
            Item item = CommandBase.getItemByText(SENDER, get(index));
            return item == null ? null : new ItemStack(item);
        } catch (Exception e) {
            return null;
        }
    }

    /** Resolves the argument as a block id, or returns Blocks.air. */
    public static Block getBlock(int index) {
        try {
            return CommandBase.getBlockByText(SENDER, get(index));
        } catch (Exception e) {
            return Blocks.air;
        }
    }
}
<#-- @formatter:on -->
