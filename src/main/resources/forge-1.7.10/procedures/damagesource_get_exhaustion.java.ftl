/*@float*/((new Object() {
    public float get(DamageSource source) {
        return source == null ? 0.0F : source.getHungerDamage();
    }
}).get(${input$damagesource}))