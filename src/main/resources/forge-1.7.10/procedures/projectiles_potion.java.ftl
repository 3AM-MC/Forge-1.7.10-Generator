<#-- Creates a splash potion entity carrying one potion effect. Forge 1.7.10 has no lingering potions. -->
<#assign _potionId = generator.map(field$potion, "potions")>
/*@Entity*/(new Object() {
	public Entity create(World level, Entity shooter) {
		try {
			net.minecraft.nbt.NBTTagList _effectList = new net.minecraft.nbt.NBTTagList();
			int _potionId = ${_potionId};
			if (_potionId > 0 && _potionId < net.minecraft.potion.Potion.potionTypes.length && net.minecraft.potion.Potion.potionTypes[_potionId] != null) {
				int _duration = net.minecraft.potion.Potion.potionTypes[_potionId].isInstant() ? 1 : 600;
				_effectList.appendTag(new net.minecraft.potion.PotionEffect(_potionId, _duration, 0, false).writeCustomPotionEffectToNBT(new NBTTagCompound()));
			}
			ItemStack _potionStack = new ItemStack(Items.potionitem, 1, 0);
			_potionStack.setTagCompound(new NBTTagCompound());
			_potionStack.getTagCompound().setTag("CustomPotionEffects", _effectList);
			net.minecraft.entity.projectile.EntityPotion _potion;
			if (shooter instanceof EntityLivingBase) {
				_potion = new net.minecraft.entity.projectile.EntityPotion(level, (EntityLivingBase) shooter, _potionStack);
			} else {
				_potion = new net.minecraft.entity.projectile.EntityPotion(level, 0.0D, 0.0D, 0.0D, _potionStack);
			}
			return _potion;
		} catch (Exception _ex) {
			return null;
		}
	}
}.create(projectileLevel, ${input$shooter}))
