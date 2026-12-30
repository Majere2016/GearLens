local _, GL = ...

-- Level 60 Forever leads. IDs identify the items, not a fixed score or drop rate.
-- Profiles and optional class lists select suggestions, not equip permissions.
-- Sources, mutually exclusive rewards and encounter requirements: TARGETS.md
GL.targets = {
    {id=13178, name="红木之环", source="黑石塔下层 · 召唤乌洛克", profiles={"heal"}},
    {id=18510, name="野性之皮", source="制皮 300 · 可交易", profiles={"heal"}},
    {id=18727, name="血红毡帽", source="斯坦索姆 · 巴瑟拉斯镇长", profiles={"heal","caster"}},
    {id=18102, name="龙骑兵长靴", source="黑石塔上层 · 雷德·黑手", profiles={"heal","caster"}},
    {id=18497, name="庄严护腕", source="厄运北 · 卫兵摩尔达等", profiles={"heal","caster"}},
    {id=18397, name="法师长老饰物", source="厄运西 · 卡雷迪斯镇长", profiles={"heal","caster"}},
    {id=18740, name="图萨丁腰带", source="斯坦索姆 · 奈鲁布恩坎", profiles={"caster"}},
    {id=13968, name="比斯巨兽之眼", source="黑石塔上层 · 任务择一", profiles={"caster"}},

    {id=17713, name="黑石戒指", source="玛拉顿 · 瑟莱德丝公主", profiles={"melee","ranged"}},
    {id=15411, name="弗丁印记", source="在梦中 · 任务择一", profiles={"melee","ranged"}},
    {id=12927, name="强击护肩", source="黑石塔上层 · 烈焰卫士艾博希尔", profiles={"melee","ranged"},
        classes={"DRUID","HUNTER","PALADIN","ROGUE","SHAMAN","WARRIOR"}},
    {id=13965, name="黑手饰物", source="黑石塔上层 · 任务择一", profiles={"melee","ranged"}},
    {id=11815, name="正义之手", source="黑石深渊 · 索瑞森大帝", profiles={"melee"}},
    {id=12653, name="撕裂之钩", source="黑石塔下层 · 暗影猎手沃什加斯", profiles={"ranged"},
        classes={"HUNTER","ROGUE","WARRIOR"}},

    {id=11669, name="阿格曼奇之戒", source="黑石深渊 · 傀儡统帅阿格曼奇", profiles={"tank"}},
    {id=22331, name="坚韧英雄指环", source="通灵学院 · 召唤库尔莫克", profiles={"tank"}},
    {id=18509, name="多彩披风", source="制皮 300 · 火抗与暗抗", profiles={"tank","melee","ranged"}},
    {id=13966, name="暴君印记", source="黑石塔上层 · 任务择一", profiles={"tank"}},
    {id=18531, name="坚硬巨槌", source="厄运北 · 戈多克贡品", profiles={"tank"}, classes={"DRUID"}},
    {id=12935, name="战争统帅护腿", source="黑石塔上层 · 雷德·黑手", profiles={"tank"}, classes={"PALADIN","WARRIOR"}},
}
