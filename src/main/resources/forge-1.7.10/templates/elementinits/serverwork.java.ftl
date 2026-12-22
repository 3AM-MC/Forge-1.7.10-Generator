<#-- @formatter:off -->
<#--
  Forge 1.7.10 server-thread work scheduler used by the wait procedure block.

  Tasks may be queued from any thread; they only ever run on the server thread
  during the END phase of TickEvent.ServerTickEvent. A task scheduled with N
  ticks becomes due at the END phase of the tick N ticks after the one during
  which it was queued (0 = the END phase of the current tick when queued while
  a tick is being processed, otherwise the next tick's END phase).

  While the dispatcher is processing the current END phase, newly due work is
  re-scanned in that same END phase before the dispatcher finishes. A task that
  keeps scheduling zero-delay work can therefore starve the tick; callers must
  yield by scheduling positive delays when they need to give other work a turn.

  In Forge 1.7.10 TickEvent.ServerTickEvent is fired on
  FMLCommonHandler.instance().bus() (the FML event bus), not on
  MinecraftForge.EVENT_BUS, so the tick listener is registered on the FML bus.
  A separate listener on MinecraftForge.EVENT_BUS clears pending tasks when the
  overworld unloads (singleplayer world exit, integrated server stop, dedicated
  server stop) so stale tasks cannot fire in a later world.
-->
package ${package}.init;

import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import cpw.mods.fml.common.gameevent.TickEvent;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.event.world.WorldEvent;

public final class ${JavaModName}ServerWork {

    private static final class Task {
        final String token;
        final long dueTick;
        final Runnable action;

        Task(String token, long dueTick, Runnable action) {
            this.token = token;
            this.dueTick = dueTick;
            this.action = action;
        }
    }

    // FML invokes @SubscribeEvent methods through ASM-generated handler classes
    // in another package, so the listener types themselves must be public.
    public static final class TickListener {
        @SubscribeEvent
        public void onServerTick(TickEvent.ServerTickEvent event) {
            if (event.phase != TickEvent.Phase.END) {
                return;
            }
            synchronized (LOCK) {
                serverTicks++;
                duringEndDispatch = true;
            }
            try {
                while (true) {
                    List<Task> due = null;
                    synchronized (LOCK) {
                        Iterator<Task> iterator = QUEUE.iterator();
                        while (iterator.hasNext()) {
                            Task task = iterator.next();
                            if (task.dueTick <= serverTicks) {
                                iterator.remove();
                                if (due == null) {
                                    due = new ArrayList<Task>();
                                }
                                due.add(task);
                            }
                        }
                    }
                    if (due == null) {
                        break;
                    }
                    for (Task task : due) {
                        try {
                            task.action.run();
                        } catch (Throwable failure) {
                            System.err.println("[${JavaModName}ServerWork] A scheduled task failed: " + failure);
                            failure.printStackTrace();
                        }
                    }
                }
            } finally {
                synchronized (LOCK) {
                    duringEndDispatch = false;
                }
            }
        }
    }

    public static final class WorldListener {
        @SubscribeEvent
        public void onWorldUnload(WorldEvent.Unload event) {
            if (event.world != null && !event.world.isRemote && event.world.provider.dimensionId == 0) {
                synchronized (LOCK) {
                    QUEUE.clear();
                    serverTicks = 0L;
                }
            }
        }
    }

    private static final Object LOCK = new Object();
    private static final ArrayDeque<Task> QUEUE = new ArrayDeque<Task>();
    private static final TickListener TICK_LISTENER = new TickListener();
    private static final WorldListener WORLD_LISTENER = new WorldListener();
    private static long serverTicks = 0L;
    private static boolean duringEndDispatch = false;
    private static boolean registered = false;

    private ${JavaModName}ServerWork() {
    }

    /**
     * Registers the listeners. Call this from the mod's preInit hook; the first
     * schedule() call also registers them as a fallback.
     */
    public static void register() {
        synchronized (LOCK) {
            if (registered) {
                return;
            }
            registered = true;
            FMLCommonHandler.instance().bus().register(TICK_LISTENER);
            MinecraftForge.EVENT_BUS.register(WORLD_LISTENER);
        }
    }

    /**
     * Runs the task on the server thread at the END phase of the server tick
     * that is {@code ticks} ticks from now (0 = end of the current tick when
     * queued from a running tick, otherwise the next tick's END phase).
     */
    public static void schedule(int ticks, Runnable action) {
        schedule(null, ticks, action);
    }

    /**
     * Like {@link #schedule(int, Runnable)}, but tags the task so that it can be
     * dropped with {@link #cancel(String)} before it runs. A null token makes
     * the task uncancellable.
     */
    public static void schedule(String token, int ticks, Runnable action) {
        if (action == null) {
            return;
        }
        register();
        synchronized (LOCK) {
            long delay = ticks < 0 ? 0L : (long) ticks;
            long dueTick = serverTicks + delay + (duringEndDispatch ? 0L : 1L);
            QUEUE.addLast(new Task(token, dueTick, action));
        }
    }

    /**
     * Drops every pending task carrying the given token.
     *
     * @return the number of tasks that were removed
     */
    public static int cancel(String token) {
        if (token == null) {
            return 0;
        }
        synchronized (LOCK) {
            int removed = 0;
            Iterator<Task> iterator = QUEUE.iterator();
            while (iterator.hasNext()) {
                Task task = iterator.next();
                if (token.equals(task.token)) {
                    iterator.remove();
                    removed++;
                }
            }
            return removed;
        }
    }
}
<#-- @formatter:on -->
