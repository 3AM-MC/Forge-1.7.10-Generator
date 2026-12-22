<#-- @formatter:off -->
<#--
  Forge 1.7.10 GUI element.

  Every GUI element produces one class with two parts:
    * ContainerMod (server + client mirror) - slots, container events and state.
    * GuiWindow (client only) - the GuiContainer that draws the background,
      widgets, labels and tooltips.

  Slots bound to a block use the tile entity at the opened position when it
  implements IInventory. Otherwise the container falls back to a temporary
  InventoryBasic; its contents are returned to the player when the GUI closes.
-->
<#include "/mcitems.ftl">
<#include "/procedures.java.ftl">
<#assign textFields = data.getComponentsOfType("TextField")>
<#assign checkboxes = data.getComponentsOfType("Checkbox")>
<#assign buttons = data.getComponentsOfType("Button")>
<#assign imageButtons = data.getComponentsOfType("ImageButton")>
<#assign sliders = data.getComponentsOfType("Slider")>
<#assign tooltips = data.getComponentsOfType("Tooltip")>
<#assign labels = data.getComponentsOfType("Label")>
<#assign images = data.getComponentsOfType("Image")>
<#assign sprites = data.getComponentsOfType("Sprite")>
<#assign hasEvents = data.hasButtonEvents() || data.hasSliderEvents() || data.hasSlotEvents()>
<#assign slotnum = 0>
<#assign usesProcedures = hasProcedure(data.onOpen) || hasProcedure(data.onTick) || hasProcedure(data.onClosed)>
<#list data.components as component>
	<#assign usesProcedures = usesProcedures || hasProcedure((component.displayCondition)! "") || hasProcedure((component.text)! "")
		|| hasProcedure((component.isCheckedProcedure)! "") || hasProcedure((component.whenSliderMoves)! "")
		|| hasProcedure((component.onClick)! "") || hasProcedure((component.onSlotChanged)! "")
		|| hasProcedure((component.onTakenFromSlot)! "") || hasProcedure((component.onStackTransfer)! "")
		|| hasProcedure((component.disablePickup)! "") || hasProcedure((component.disablePlacement)! "")
		|| hasProcedure((component.spriteIndex)! "")>
</#list>
<#--
  A checkbox condition can be shared by the client window and the server
  container only when it is a logic procedure whose inputs exist on both
  sides. The container provides the same names as the client window.
-->
<#function canEvaluateCheckboxInitial component>
	<#local condition = component.isCheckedProcedure!"" />
	<#if !hasProcedure(condition) || !hasReturnValueOf(condition, "logic")>
		<#return false />
	</#if>
	<#list (condition.getDependencies(generator.getWorkspace()))![] as dependency>
		<#if !["entity", "world", "x", "y", "z"]?seq_contains(dependency.getName())>
			<#return false />
		</#if>
	</#list>
	<#return true />
</#function>
package ${package}.client.gui;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Supplier;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.GuiButton;
import net.minecraft.client.gui.GuiTextField;
import net.minecraft.client.gui.inventory.GuiContainer;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.inventory.Container;
import net.minecraft.inventory.IInventory;
import net.minecraft.inventory.InventoryBasic;
import net.minecraft.inventory.Slot;
import net.minecraft.item.ItemStack;
import net.minecraft.tileentity.TileEntity;
import net.minecraft.util.ResourceLocation;
import net.minecraft.util.StatCollector;
import net.minecraft.world.World;
import cpw.mods.fml.client.config.GuiCheckBox;
import cpw.mods.fml.client.config.GuiSlider;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import org.lwjgl.input.Keyboard;
import org.lwjgl.opengl.GL11;

import ${package}.${JavaModName};
import ${package}.init.${JavaModName}GUIs;
import ${package}.network.${name}GuiMessages;
<#if hasProcedure(data.onOpen) || hasProcedure(data.onTick) || hasProcedure(data.onClosed)>
import ${package}.util.MCBlockState;
</#if>
<#if usesProcedures>
import ${package}.procedures.*;
</#if>

public class ${name}Gui {

	<#-- Slider values are snapped to the configured step on both sides of the connection. -->
	private static double quantizeSliderValue(double value, double min, double max, double step) {
		if (Double.isNaN(value) || value < min)
			value = min;
		else if (value > max)
			value = max;
		if (!(step > 0.0D) || Double.isInfinite(step) || !(max > min))
			return value;
		double snapped = min + Math.round((value - min) / step) * step;
		if (snapped < min)
			return min;
		if (snapped > max)
			return max;
		return snapped;
	}

	<#-- Formats a value with enough decimals for the step and the lower bound. -->
	private static String formatSliderValue(double value, double min, double step) {
		if (!Double.isFinite(value))
			return Double.toString(value);
		int decimals = 0;
		if (Double.isFinite(step) && step > 0.0D)
			decimals = Math.max(decimals, Math.max(0, java.math.BigDecimal.valueOf(step).stripTrailingZeros().scale()));
		if (Double.isFinite(min))
			decimals = Math.max(decimals, Math.max(0, java.math.BigDecimal.valueOf(min).stripTrailingZeros().scale()));
		decimals = Math.min(decimals, 10);
		return java.math.BigDecimal.valueOf(value).setScale(decimals, java.math.RoundingMode.HALF_UP).toPlainString();
	}

	public static class ContainerMod extends Container implements Supplier<Map<Integer, Slot>> {

		public final World world;
		public final EntityPlayer entity;
		public final int x, y, z;

		private final IInventory internal;
		private final Map<Integer, Slot> customSlots = new HashMap<>();

		public ContainerMod(EntityPlayer player, World world, int x, int y, int z) {
			this.world = world;
			this.entity = player;
			this.x = x;
			this.y = y;
			this.z = z;
			IInventory _internal = new InventoryBasic("", true, Math.max(1, ${data.getMaxSlotID() + 1}));
			TileEntity _tile = world.getTileEntity(x, y, z);
			if (_tile instanceof IInventory) {
				_internal = (IInventory) _tile;
			}
			this.internal = _internal;

			<#if data.type == 1>
			<#list data.components as component>
			<#if component.getClass().getSimpleName()?ends_with("Slot")>
			<#assign slotnum += 1>
			this.customSlots.put(${component.id}, this.addSlotToContainer(new Slot(this.internal, ${component.id}, ${component.gx(data.width) + 1}, ${component.gy(data.height) + 1}) {
				private final int slot = ${component.id};
				<#if hasProcedure(component.onStackTransfer)>
				private int lastStackSize;
				private net.minecraft.item.Item lastItem;
				private int lastItemDamage;

				{
					ItemStack initial = this.getStack();
					this.lastStackSize = initial == null ? 0 : initial.stackSize;
					this.lastItem = initial == null ? null : initial.getItem();
					this.lastItemDamage = initial == null ? 0 : initial.getItemDamage();
				}
				</#if>

				<#if component.disablePickup?? && (hasProcedure(component.disablePickup) || component.disablePickup.getFixedValue())>
				@Override public boolean canTakeStack(EntityPlayer player) {
					return <@procedureOBJToConditionCode component.disablePickup false true {"entity": "player", "itemstack": "this.getStack()", "world": "ContainerMod.this.world", "x": "ContainerMod.this.x", "y": "ContainerMod.this.y", "z": "ContainerMod.this.z"}/>;
				}
				</#if>

				<#if hasProcedure(component.onSlotChanged) || hasProcedure(component.onStackTransfer)>
				@Override public void onSlotChanged() {
					super.onSlotChanged();
					<#if hasProcedure(component.onStackTransfer)>
					ItemStack current = this.getStack();
					int currentSize = current == null ? 0 : current.stackSize;
					net.minecraft.item.Item currentItem = current == null ? null : current.getItem();
					int currentDamage = current == null ? 0 : current.getItemDamage();
					int delta = (currentItem == this.lastItem && currentDamage == this.lastItemDamage) ? currentSize - this.lastStackSize
							: (current == null ? -this.lastStackSize : currentSize);
					this.lastStackSize = currentSize;
					this.lastItem = currentItem;
					this.lastItemDamage = currentDamage;
					if (delta != 0)
						slotChanged(${component.id}, 2, delta);
					</#if>
					<#if hasProcedure(component.onSlotChanged)>
					slotChanged(${component.id}, 0, 0);
					</#if>
				}
				</#if>

				<#if hasProcedure(component.onTakenFromSlot)>
				@Override public void onPickupFromSlot(EntityPlayer player, ItemStack stack) {
					slotChanged(${component.id}, 1, stack == null ? 0 : stack.stackSize);
					super.onPickupFromSlot(player, stack);
				}
				</#if>

				<#if component.getClass().getSimpleName() == "InputSlot">
				<#if component.disablePlacement?? && (hasProcedure(component.disablePlacement) || component.disablePlacement.getFixedValue())>
				@Override public boolean isItemValid(ItemStack stack) {
					return !(<@procedureOBJToConditionCode component.disablePlacement true false {"itemstack": "stack", "entity": "ContainerMod.this.entity", "world": "ContainerMod.this.world", "x": "ContainerMod.this.x", "y": "ContainerMod.this.y", "z": "ContainerMod.this.z"}/>);
				}
				<#elseif mcItemIsBean(component.inputLimit) && mcItemRaw(component.inputLimit)?has_content && !mcItemRaw(component.inputLimit)?starts_with("TAG:")>
				@Override public boolean isItemValid(ItemStack stack) {
					return ${mappedMCItemToItem(component.inputLimit)} == stack.getItem();
				}
				</#if>
				<#elseif component.getClass().getSimpleName() == "OutputSlot">
				@Override public boolean isItemValid(ItemStack stack) {
					return false;
				}
				</#if>
			}));
			</#if>
			</#list>

			<#assign coffx = data.getInventorySlotsX()>
			<#assign coffy = data.getInventorySlotsY()>
			for (int si = 0; si < 3; ++si)
				for (int sj = 0; sj < 9; ++sj)
					this.addSlotToContainer(new Slot(player.inventory, sj + (si + 1) * 9, ${coffx} + 8 + sj * 18, ${coffy} + 84 + si * 18));
			for (int si = 0; si < 9; ++si)
				this.addSlotToContainer(new Slot(player.inventory, si, ${coffx} + 8 + si * 18, ${coffy} + 142));
			</#if>

			if (!world.isRemote) {
				<#list textFields as component>
				${JavaModName}GUIs.State.putServer(player, "${component.getName()}", 0, "");
				</#list>
				<#list checkboxes as component>
				<#if canEvaluateCheckboxInitial(component)>
				{
					boolean ${component.getName()}Initial = false;
					try {
						Entity entity = player;
						${component.getName()}Initial = <@procedureOBJToConditionCode component.isCheckedProcedure/>;
					} catch (RuntimeException | LinkageError exception) {
						${component.getName()}Initial = false;
					}
					${JavaModName}GUIs.State.setServerAndSync(player, "${component.getName()}", 1, Boolean.valueOf(${component.getName()}Initial));
				}
				<#else>
				${JavaModName}GUIs.State.setServerAndSync(player, "${component.getName()}", 1, false);
				</#if>
				</#list>
				<#list sliders as component>
				${JavaModName}GUIs.State.putServer(player, "${component.getName()}", 2, ${name}Gui.quantizeSliderValue(${component.value?c}, ${component.min?c}, ${component.max?c}, ${component.step?c}));
				</#list>
				<#if hasProcedure(data.onOpen)>
				if (!world.isRemote) {
					Entity entity = player;
					MCBlockState blockstate = new MCBlockState(world.getBlock(x, y, z), world.getBlockMetadata(x, y, z));
					<@procedureOBJToCode data.onOpen/>
				}
				</#if>
			}
		}

		@Override public Map<Integer, Slot> get() {
			return this.customSlots;
		}

		@Override public boolean canInteractWith(EntityPlayer player) {
			return this.internal.isUseableByPlayer(player);
		}

		<#if data.type == 1>
		@Override public ItemStack transferStackInSlot(EntityPlayer player, int index) {
			ItemStack itemstack = null;
			Slot slot = (Slot) this.inventorySlots.get(index);
			if (slot != null && slot.getHasStack()) {
				ItemStack stack = slot.getStack();
				itemstack = stack.copy();
				boolean moved;
				if (index < ${slotnum}) {
					moved = this.mergeItemStack(stack, ${slotnum}, this.inventorySlots.size(), true);
				} else {
					moved = this.mergeItemStack(stack, 0, ${slotnum}, false);
					if (!moved) {
						if (index < ${slotnum} + 27)
							moved = this.mergeItemStack(stack, ${slotnum} + 27, this.inventorySlots.size(), true);
						else
							moved = this.mergeItemStack(stack, ${slotnum}, ${slotnum} + 27, false);
					}
				}
				if (!moved)
					return null;

				if (stack.stackSize == 0)
					slot.putStack((ItemStack) null);
				else
					slot.onSlotChanged();

				if (stack.stackSize == itemstack.stackSize)
					return null;

				slot.onPickupFromSlot(player, stack);
			}
			return itemstack;
		}
		</#if>

		@Override public void detectAndSendChanges() {
			super.detectAndSendChanges();
			<#if hasEvents>
			${JavaModName}GUIs.State.drainEvents(this.entity);
			</#if>
			<#if hasProcedure(data.onTick)>
			if (!this.world.isRemote) {
				Entity entity = this.entity;
				MCBlockState blockstate = new MCBlockState(this.world.getBlock(this.x, this.y, this.z), this.world.getBlockMetadata(this.x, this.y, this.z));
				<@procedureOBJToCode data.onTick/>
			}
			</#if>
		}

		@Override public void onContainerClosed(EntityPlayer player) {
			super.onContainerClosed(player);
			<#if hasEvents>
			${JavaModName}GUIs.State.drainEvents(player);
			</#if>
			<#if hasProcedure(data.onClosed)>
			if (!player.worldObj.isRemote) {
				Entity entity = player;
				World world = player.worldObj;
				int x = this.x, y = this.y, z = this.z;
				MCBlockState blockstate = new MCBlockState(world.getBlock(x, y, z), world.getBlockMetadata(x, y, z));
				<@procedureOBJToCode data.onClosed/>
			}
			</#if>

			if (!player.worldObj.isRemote && this.internal instanceof InventoryBasic) {
				for (int i = 0; i < this.internal.getSizeInventory(); ++i) {
					ItemStack stack = this.internal.getStackInSlot(i);
					if (stack != null) {
						player.dropPlayerItemWithRandomChoice(stack, false);
						this.internal.setInventorySlotContents(i, (ItemStack) null);
					}
				}
			}

			${JavaModName}GUIs.State.clearServer(player);
			<#if hasEvents>
			${JavaModName}GUIs.State.clearEvents(player);
			</#if>
		}

		<#if data.hasSlotEvents()>
		private void slotChanged(int slotid, int ctype, int meta) {
			if (this.world != null && this.world.isRemote)
				${name}GuiMessages.sendSlot(slotid, ctype, meta, this.x, this.y, this.z);
		}
		</#if>
	}

	@SideOnly(Side.CLIENT) public static class GuiWindow extends GuiContainer {

		private final World world;
		private final int x, y, z;
		private final EntityPlayer entity;

		<#list textFields as component>
		private GuiTextField ${component.getName()};
		private String ${component.getName()}Last = "";
		</#list>
		<#list checkboxes as component>
		private GuiCheckBox ${component.getName()};
		private boolean ${component.getName()}Last = false;
		</#list>
		<#list sliders as component>
		private GuiSlider ${component.getName()};
		private double ${component.getName()}Last = 0;
		</#list>
		private boolean applyingState = false;

		<#if data.renderBgLayer>
		private static final ResourceLocation BACKGROUND = new ResourceLocation("${modid}:textures/screens/${registryname}.png");
		</#if>

		public GuiWindow(ContainerMod container) {
			super(container);
			this.world = container.world;
			this.x = container.x;
			this.y = container.y;
			this.z = container.z;
			this.entity = container.entity;
			this.xSize = ${data.width};
			this.ySize = ${data.height};
		}

		<#-- FML's updateSlider() still calls the ISlider callback, so the guard suppresses re-entry and the caller sends the value itself. -->
		private void applySliderValue(GuiSlider slider, double value, double min, double max, double step) {
			this.applyingState = true;
			try {
				slider.setValue(value);
				slider.updateSlider();
			} finally {
				this.applyingState = false;
			}
			slider.displayString = slider.dispString + ${name}Gui.formatSliderValue(slider.getValue(), min, step) + slider.suffix;
		}

		@Override public void initGui() {
			super.initGui();
			this.buttonList.clear();
			Keyboard.enableRepeatEvents(true);

			<#assign tfid = 0>
			<#list textFields as component>
			this.${component.getName()} = new GuiTextField(this.fontRendererObj,
					this.guiLeft + ${component.gx(data.width)}, this.guiTop + ${component.gy(data.height)},
					${component.width}, ${component.height});
			this.${component.getName()}.setMaxStringLength(32767);
			this.${component.getName()}.setText(${JavaModName}GUIs.State.getClientString("${component.getName()}", ""));
			this.${component.getName()}Last = this.${component.getName()}.getText();
			<#assign tfid += 1>
			</#list>

			<#assign btid = 0>
			<#list buttons as component>
			this.buttonList.add(new GuiButton(${btid}, this.guiLeft + ${component.gx(data.width)},
					this.guiTop + ${component.gy(data.height)}, ${component.width}, ${component.height},
					StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}")));
			<#assign btid += 1>
			</#list>

			<#list imageButtons as component>
			this.buttonList.add(new ImageButton(${btid}, this.guiLeft + ${component.gx(data.width)},
					this.guiTop + ${component.gy(data.height)}, ${component.getWidth(w.getWorkspace())},
					${component.getHeight(w.getWorkspace())},
					new ResourceLocation("${modid}:textures/screens/atlas/${component.getName()}.png")));
			<#assign btid += 1>
			</#list>

			<#list checkboxes as component>
			Boolean ${component.getName()}State = ${JavaModName}GUIs.State.getClientBoolean("${component.getName()}");
			boolean ${component.getName()}Initial = false;
			<#if canEvaluateCheckboxInitial(component)>
			if (${component.getName()}State == null) {
				try {
					${component.getName()}Initial = <@procedureOBJToConditionCode component.isCheckedProcedure/>;
				} catch (RuntimeException | LinkageError exception) {
					${component.getName()}Initial = false;
				}
			}
			</#if>
			if (${component.getName()}State != null)
				${component.getName()}Initial = ${component.getName()}State.booleanValue();
			this.${component.getName()} = new GuiCheckBox(${btid}, this.guiLeft + ${component.gx(data.width)},
					this.guiTop + ${component.gy(data.height)},
					StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}"),
					${component.getName()}Initial);
			this.${component.getName()}Last = ${component.getName()}Initial;
			this.buttonList.add(this.${component.getName()});
			<#assign btid += 1>
			</#list>

			<#assign slid = 0>
			<#list sliders as component>
			double ${component.getName()}Initial = ${name}Gui.quantizeSliderValue(${component.value?c}, ${component.min?c}, ${component.max?c}, ${component.step?c});
			this.${component.getName()} = new GuiSlider(${btid}, this.guiLeft + ${component.gx(data.width)},
					this.guiTop + ${component.gy(data.height)}, ${component.width}, ${component.height},
					StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}_prefix"),
					StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}_suffix"),
					${component.min?c}, ${component.max?c}, ${component.getName()}Initial, true, true, new GuiSlider.ISlider() {
						@Override public void onChangeSliderValue(GuiSlider slider) {
							if (!GuiWindow.this.applyingState) {
								double value = ${name}Gui.quantizeSliderValue(slider.getValue(), ${component.min?c}, ${component.max?c}, ${component.step?c});
								GuiWindow.this.applySliderValue(slider, value, ${component.min?c}, ${component.max?c}, ${component.step?c});
								${JavaModName}GUIs.State.putClient("${component.getName()}", Double.valueOf(value));
								${JavaModName}GUIs.State.sendToServer("${component.getName()}", 2, value);
								<#if data.hasSliderEvents()>
								${name}GuiMessages.sendSlider(${slid}, value, GuiWindow.this.x, GuiWindow.this.y, GuiWindow.this.z);
								</#if>
							}
						}
					});
			this.${component.getName()}Last = ${component.getName()}Initial;
			this.applySliderValue(this.${component.getName()}, ${component.getName()}Initial, ${component.min?c}, ${component.max?c}, ${component.step?c});
			this.buttonList.add(this.${component.getName()});
			<#assign btid += 1>
			<#assign slid += 1>
			</#list>
		}

		@Override public void drawScreen(int mouseX, int mouseY, float partialTicks) {
			super.drawScreen(mouseX, mouseY, partialTicks);

			<#list textFields as component>
			this.${component.getName()}.drawTextBox();
			if (this.${component.getName()}.getText().isEmpty() && !this.${component.getName()}.isFocused()) {
				this.fontRendererObj.drawString(StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}"),
						this.guiLeft + ${component.gx(data.width) + 4},
						this.guiTop + ${component.gy(data.height) + (component.height - 8) / 2}, 0x808080);
			}
			</#list>

			<#if tooltips?has_content>
			boolean customTooltipShown = false;
			</#if>
			<#list tooltips as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>)
			</#if>
			if (mouseX > this.guiLeft + ${component.gx(data.width)} && mouseX < this.guiLeft + ${component.gx(data.width) + component.width}
					&& mouseY > this.guiTop + ${component.gy(data.height)} && mouseY < this.guiTop + ${component.gy(data.height) + component.height}) {
				<#if hasProcedure(component.text)>
				String hoverText = <@procedureOBJToStringCode component.text/>;
				if (hoverText != null)
					this.drawHoveringText(Arrays.asList(hoverText.split("\n")), mouseX, mouseY, this.fontRendererObj);
				<#else>
				this.drawHoveringText(Arrays.asList(StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}")),
						mouseX, mouseY, this.fontRendererObj);
				</#if>
				customTooltipShown = true;
			}
			</#list>
		}

		@Override protected void drawGuiContainerBackgroundLayer(float partialTicks, int mouseX, int mouseY) {
			GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
			GL11.glEnable(GL11.GL_BLEND);

			<#if data.renderBgLayer>
			this.mc.getTextureManager().bindTexture(BACKGROUND);
			this.drawTexturedModalRect(this.guiLeft, this.guiTop, 0, 0, this.xSize, this.ySize);
			</#if>

			<#list images as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>) {
			</#if>
			this.mc.getTextureManager().bindTexture(new ResourceLocation("${modid}:textures/screens/${component.image}"));
			this.drawTexturedModalRect(this.guiLeft + ${component.gx(data.width)}, this.guiTop + ${component.gy(data.height)}, 0, 0,
					${component.getWidth(w.getWorkspace())}, ${component.getHeight(w.getWorkspace())});
			<#if hasProcedure(component.displayCondition)>
			}
			</#if>
			</#list>

			<#list sprites as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>) {
			</#if>
			this.mc.getTextureManager().bindTexture(new ResourceLocation("${modid}:textures/screens/${component.sprite}"));
			this.drawTexturedModalRect(this.guiLeft + ${component.gx(data.width)}, this.guiTop + ${component.gy(data.height)},
					<#if component.getWidth(w.getWorkspace()) gt component.getHeight(w.getWorkspace())>${component.getWidth(w.getWorkspace())} * <#if hasProcedure(component.spriteIndex)>Math.min(Math.max((int) (<@procedureOBJToNumberCode component.spriteIndex/>), 0), ${component.spritesCount - 1})<#else>${component.spriteIndex.getFixedValue()?int}</#if>, 0<#else>0, ${component.getHeight(w.getWorkspace())} * <#if hasProcedure(component.spriteIndex)>Math.min(Math.max((int) (<@procedureOBJToNumberCode component.spriteIndex/>), 0), ${component.spritesCount - 1})<#else>${component.spriteIndex.getFixedValue()?int}</#if></#if>,
					${component.getWidth(w.getWorkspace())}, ${component.getHeight(w.getWorkspace())});
			<#if hasProcedure(component.displayCondition)>
			}
			</#if>
			</#list>

			GL11.glDisable(GL11.GL_BLEND);
		}

		@Override protected void drawGuiContainerForegroundLayer(int mouseX, int mouseY) {
			<#list labels as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>)
			</#if>
			this.fontRendererObj.<#if component.hasShadow>drawStringWithShadow<#else>drawString</#if>(
					<#if hasProcedure(component.text)><@procedureOBJToStringCode component.text/><#else>StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}")</#if>,
					${component.gx(data.width)}, ${component.gy(data.height)}, ${component.color.getRGB()?c});
			</#list>
		}

		@Override public void updateScreen() {
			super.updateScreen();

			<#list textFields as component>
			String ${component.getName()}State = ${JavaModName}GUIs.State.getClientString("${component.getName()}", null);
			if (${component.getName()}State != null && !${component.getName()}State.equals(this.${component.getName()}.getText())) {
				this.${component.getName()}.setText(${component.getName()}State);
				this.${component.getName()}Last = ${component.getName()}State;
			}
			String ${component.getName()}Current = this.${component.getName()}.getText();
			if (!${component.getName()}Current.equals(this.${component.getName()}Last)) {
				this.${component.getName()}Last = ${component.getName()}Current;
				${JavaModName}GUIs.State.sendToServer("${component.getName()}", 0, ${component.getName()}Current);
			}
			this.${component.getName()}.updateCursorCounter();
			</#list>

			<#list checkboxes as component>
			Boolean ${component.getName()}State = ${JavaModName}GUIs.State.getClientBoolean("${component.getName()}");
			if (${component.getName()}State != null && ${component.getName()}State.booleanValue() != this.${component.getName()}.isChecked()) {
				this.${component.getName()}.setIsChecked(${component.getName()}State.booleanValue());
				this.${component.getName()}Last = ${component.getName()}State.booleanValue();
			}
			if (this.${component.getName()}.isChecked() != this.${component.getName()}Last) {
				this.${component.getName()}Last = this.${component.getName()}.isChecked();
				${JavaModName}GUIs.State.sendToServer("${component.getName()}", 1, this.${component.getName()}.isChecked());
			}
			</#list>

			<#list sliders as component>
			Double ${component.getName()}State = ${JavaModName}GUIs.State.getClientDouble("${component.getName()}");
			if (${component.getName()}State != null) {
				double ${component.getName()}Target = ${name}Gui.quantizeSliderValue(${component.getName()}State.doubleValue(), ${component.min?c}, ${component.max?c}, ${component.step?c});
				if (Math.abs(${component.getName()}Target - this.${component.getName()}.getValue()) > 0.0001D) {
					this.applySliderValue(this.${component.getName()}, ${component.getName()}Target, ${component.min?c}, ${component.max?c}, ${component.step?c});
					this.${component.getName()}Last = ${component.getName()}Target;
				}
			}
			</#list>

			<#list buttons as component>
			<#if hasProcedure(component.displayCondition)>
			for (Object buttonObj : this.buttonList) {
				GuiButton button = (GuiButton) buttonObj;
				if (button.id == ${component?index})
					button.visible = <@procedureOBJToConditionCode component.displayCondition/>;
			}
			</#if>
			</#list>
			<#list imageButtons as component>
			<#if hasProcedure(component.displayCondition)>
			for (Object buttonObj : this.buttonList) {
				GuiButton button = (GuiButton) buttonObj;
				if (button.id == ${buttons?size + component?index})
					button.visible = <@procedureOBJToConditionCode component.displayCondition/>;
			}
			</#if>
			</#list>
		}

		@Override protected void keyTyped(char typedChar, int keyCode) {
			if (keyCode == 1) {
				sendStateToServer();
				this.mc.thePlayer.closeScreen();
				return;
			}

			<#list textFields as component>
			if (this.${component.getName()}.isFocused()) {
				this.${component.getName()}.textboxKeyTyped(typedChar, keyCode);
				return;
			}
			</#list>

			if (keyCode == this.mc.gameSettings.keyBindInventory.getKeyCode()) {
				sendStateToServer();
				this.mc.thePlayer.closeScreen();
				return;
			}

			super.keyTyped(typedChar, keyCode);
		}

		private void sendStateToServer() {
			<#list textFields as component>
			${JavaModName}GUIs.State.sendToServer("${component.getName()}", 0, this.${component.getName()}.getText());
			</#list>
			<#list checkboxes as component>
			${JavaModName}GUIs.State.sendToServer("${component.getName()}", 1, this.${component.getName()}.isChecked());
			</#list>
			<#list sliders as component>
			${JavaModName}GUIs.State.sendToServer("${component.getName()}", 2, ${name}Gui.quantizeSliderValue(this.${component.getName()}.getValue(), ${component.min?c}, ${component.max?c}, ${component.step?c}));
			</#list>
		}

		<#if textFields?has_content>
		@Override protected void mouseClicked(int mouseX, int mouseY, int mouseButton) {
			<#list textFields as component>
			this.${component.getName()}.mouseClicked(mouseX, mouseY, mouseButton);
			</#list>
			super.mouseClicked(mouseX, mouseY, mouseButton);
		}
		</#if>

		@Override protected void actionPerformed(GuiButton button) {
			<#if data.hasButtonEvents()>
			<#assign index = 0>
			<#list buttons as component>
			if (button.id == ${index}) {
				${name}GuiMessages.sendButton(${index}, this.x, this.y, this.z);
				return;
			}
			<#assign index += 1>
			</#list>
			<#list imageButtons as component>
			if (button.id == ${index}) {
				${name}GuiMessages.sendButton(${index}, this.x, this.y, this.z);
				return;
			}
			<#assign index += 1>
			</#list>
			</#if>
		}

		@Override public void onGuiClosed() {
			super.onGuiClosed();
			Keyboard.enableRepeatEvents(false);
			${JavaModName}GUIs.State.clearClient();
		}

		<#if data.doesPauseGame>
		@Override public boolean doesGuiPauseGame() {
			return true;
		}
		</#if>

		<#if imageButtons?has_content>
		private static class ImageButton extends GuiButton {

			private final ResourceLocation texture;

			public ImageButton(int id, int x, int y, int width, int height, ResourceLocation texture) {
				super(id, x, y, width, height, "");
				this.texture = texture;
			}

			@Override public void drawButton(Minecraft mc, int mouseX, int mouseY) {
				if (!this.visible)
					return;
				boolean hovered = mouseX >= this.xPosition && mouseY >= this.yPosition && mouseX < this.xPosition + this.width
						&& mouseY < this.yPosition + this.height;
				mc.getTextureManager().bindTexture(this.texture);
				GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
				this.drawTexturedModalRect(this.xPosition, this.yPosition, 0, hovered ? this.height : 0, this.width, this.height);
			}
		}
		</#if>
	}

}
<#-- @formatter:on -->
