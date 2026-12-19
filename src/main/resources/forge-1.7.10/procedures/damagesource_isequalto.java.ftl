((new Object() {
    public boolean check(DamageSource source, String type) {
        return source != null && source.getDamageType() != null && source.getDamageType().equals(type);
    }
}).check(${input$damagesource}, "${generator.map(field$damagetype, "damagesource_types")}"))