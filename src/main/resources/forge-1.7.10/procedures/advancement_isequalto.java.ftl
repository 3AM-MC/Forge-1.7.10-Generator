<#assign _adv = generator.map(field$achievement, "achievements")>
((new Object() {
    public boolean isEqual(Object advancement, String statId) {
        if (advancement == null || statId == null || statId.length() == 0) return false;
        String _id = advancement instanceof net.minecraft.stats.StatBase ? ((net.minecraft.stats.StatBase) advancement).statId : String.valueOf(advancement);
        return statId.equals(_id);
    }
}).isEqual(advancement, String.valueOf(${_adv})))