((new Object() {
    public boolean check(DamageSource source, String tag) {
        if (source == null || tag == null) return false;
        String _t = tag.trim().toLowerCase();
        if (_t.startsWith("minecraft:")) _t = _t.substring(10);
        String _type = source.getDamageType() == null ? "" : source.getDamageType();
        if (_t.equals("is_fire")) return source.isFireDamage() || _type.equals("inFire") || _type.equals("onFire") || _type.equals("lava") || _type.equals("hotFloor") || _type.equals("campfire") || _type.equals("unattributedFireball") || _type.equals("fireworks");
        if (_t.equals("is_projectile")) return source.isProjectile() || _type.equals("arrow") || _type.equals("thrown") || _type.equals("fireball") || _type.equals("witherSkull") || _type.equals("fireworks") || _type.equals("trident");
        if (_t.equals("is_explosion")) return source.isExplosion() || _type.equals("explosion") || _type.equals("explosion.player") || _type.equals("fireworks");
        if (_t.equals("is_fall")) return _type.equals("fall") || _type.equals("flyIntoWall") || _type.equals("stalagmite") || _type.equals("fallingStalactite");
        if (_t.equals("is_drowning")) return source == DamageSource.drown || _type.equals("drown");
        if (_t.equals("is_freezing")) return _type.equals("freeze");
        if (_t.equals("is_lightning")) return _type.equals("lightningBolt");
        if (_t.equals("bypasses_armor")) return source.isUnblockable() || source.isDamageAbsolute();
        if (_t.equals("bypasses_invulnerability")) return source.canHarmInCreative();
        if (_t.equals("bypasses_magic")) return source.isMagicDamage();
        if (_t.equals("witch_resistant_to")) return source.isMagicDamage();
        if (_t.equals("bypasses_effects") || _t.equals("bypasses_resistance") || _t.equals("bypasses_enchantments") || _t.equals("bypasses_shield") || _t.equals("bypasses_cooldown")) return false;
        return false;
    }
}).check(${input$damagesource}, ${input$tag}))