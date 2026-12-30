-- Offline UI examples only. Character sheets, inventories, and net changes
-- are synthetic. Neither the TOC nor the in-game scanner loads this file.
local _, GL = ...
GL.preview = true

local examples = {
    heal = {
        name="神圣牧师", detail="亮木法杖 · 坚贞 8 件",
        stats={class="PRIEST", hp=3650, sta=147, mana=6750, int=342, spi=304, mp5=74,
            spellCrit=9.2, spellHit=1, haste=3.5, heal=485, sp=235, school="暗影"},
        worn={[1]="坚贞头冠", [2]="水晶之星", [8]="坚贞长靴", [9]="坚贞护腕",
            [11]="白石戒指", [13]="石楠之环", [15]="档案员斗篷", [16]="亮木法杖"},
        bag={
            {16,"staff","祈福",4,{heal=58,int=12,spi=-6}},
            {11,"ring","纯源质指环",4,{heal=21,mp5=6,sta=-4}},
            {2,"amulet","生命项链",3,{heal=28,int=7,spi=3}},
            {15,"cloak","月光披风",3,{heal=16,int=5,mp5=3}},
            {13,"trinket","沉思宝珠",3,{heal=-18,mp5=-4,spi=12}},
        },
    },
    caster = {
        name="暗影牧师", detail="暗影法术 · 单体输出",
        stats={class="PRIEST", hp=3520, sta=142, mana=5880, int=284, spi=208, mp5=57,
            spellCrit=11.5, spellHit=7, haste=3.2, heal=280, sp=408, school="暗影"},
        worn={[1]="虔诚头冠", [2]="黑暗顾问坠饰", [5]="虔诚长袍", [6]="虔诚腰带",
            [8]="虔诚软鞋", [9]="虔诚护腕", [13]="天然抗性饰物", [16]="亮木法杖"},
        bag={
            {16,"staff","咒逐",4,{sp=45,int=4,spellHit=1}},
            {5,"robe","冬夜法袍",3,{sp=24,int=-3,spellCrit=1}},
            {2,"amulet","黑暗顾问宝石",3,{sp=15,int=6,mp5=4}},
            {13,"trinket","石楠之环",3,{sp=15,spellHit=1}},
            {9,"bracer","奥术护腕",3,{sp=-17,int=3,spellHit=-1}},
        },
    },
    melee = {
        name="战斗潜行者", detail="双持剑 · 近战输出", equippedCount=17,
        stats={class="ROGUE", hp=3860, sta=163, agi=290, str=117, mana=0,
            ap=837, rap=652, hit=4.5, crit=23.2, haste=5, weaponDps=62.5},
        worn={[2]="黑石项链", [3]="迅影肩甲", [6]="迅影腰带", [11]="痛苦指环",
            [13]="正义徽记", [15]="黑爵士的斗篷", [16]="痛击之刃"},
        bag={
            {16,"sword","克罗之刃",4,{weaponDps=6.2,crit=1,str=5}},
            {11,"ring","迅击戒指",4,{ap=27,crit=1,sta=-4}},
            {3,"shoulder","夜幕杀手护肩",4,{agi=13,hit=1.5}},
            {6,"belt","暗影追猎腰带",3,{agi=10,ap=15}},
            {15,"cloak","狡诈披风",3,{agi=3,hit=-1,ap=-14}},
        },
    },
    ranged = {
        name="兽王猎人", detail="远程武器 · 单体输出",
        stats={class="HUNTER", hp=3920, sta=164, agi=308, str=86, mana=3420,
            ap=623, rap=1040, hit=3.5, crit=18.5, haste=13, rangedDps=34.5},
        worn={[2]="丛林护符", [3]="野兽追猎者衬肩", [6]="野兽追猎者腰带",
            [9]="野兽追猎者护腕", [11]="猎鹰指环", [13]="敏捷徽记", [15]="森林披风", [18]="上古骨弓"},
        bag={
            {18,"bow","飓风",4,{rangedDps=5.7,rap=8}},
            {3,"shoulder","巨人追猎者肩饰",4,{agi=14,hit=1}},
            {9,"bracer","射手护腕",3,{agi=8,rap=14,crit=1}},
            {11,"ring","精确瞄准戒指",3,{rap=17,hit=1}},
            {6,"belt","野狼腰带",3,{agi=-12,hit=-1,sta=9}},
        },
    },
    tank = {
        name="野性德鲁伊", detail="巨熊形态 · 混合承伤",
        stats={class="DRUID", bear=true, hp=5760, sta=274, agi=148, mana=2990,
            armor=8450, defense=317, dodge=16.2, dodgePerAgi=0.05, parry=0,
            shield=false, block=0, blockValue=0, fire=82, frost=21, nature=34, shadow=12, arcane=18},
        worn={[2]="野兽之眼", [5]="野性之心外衣", [7]="野性之心褶裙", [11]="巨熊指环",
            [12]="耐力之戒", [13]="坚石徽记", [15]="石像鬼斗篷", [16]="铁木法杖"},
        bag={
            {16,"staff","典狱官法杖",4,{armor=160,defense=8,sta=7}},
            {15,"cloak","野火斗篷",3,{fire=14,shadow=5,sta=5,armor=-8}},
            {5,"robe","战熊背心",3,{armor=54,sta=10,agi=-4}},
            {2,"amulet","龙火护符",3,{fire=15,sta=4,defense=-2}},
            {11,"ring","迅捷指环",3,{sta=-12,agi=8,defense=-3}},
        },
    },
}

-- Slot, icon, quality and an illustrative NET change against the worn item.
local goals = {
    [13178]={11,"ring",3,{heal=22,mp5=6,int=-3}},
    [18510]={15,"cloak",4,{heal=35,int=6,sta=4}},
    [18727]={1,"helm",3,{heal=13,sp=18,int=-2,spi=-6}},
    [18102]={8,"boots",3,{heal=-9,sp=11,int=6,fire=8}},
    [18497]={9,"bracer",3,{heal=9,sp=8,int=4,spi=-3}},
    [18397]={2,"amulet",3,{heal=5,sp=-9,int=6,arcane=10}},
    [18740]={6,"belt",3,{sp=9,int=5,spi=3}},
    [13968]={13,"trinket",3,{spellCrit=1,sta=-3}},
    [17713]={11,"ring",3,{ap=16,rap=16,hit=1,sta=-4}},
    [15411]={2,"amulet",3,{crit=1,ap=18,rap=18,sta=-7}},
    [12927]={3,"shoulder",3,{ap=24,rap=24,hit=1.5,agi=-6}},
    [13965]={13,"trinket",3,{crit=1,sta=-4}},
    [11815]={13,"trinket",3,{ap=12,sta=-4}},
    [12653]={18,"bow",3,{rangedDps=-4.27,rap=22}},
    [11669]={11,"ring",3,{armor=60,defense=5,sta=6}},
    [22331]={12,"ring",3,{defense=7,str=7,sta=3}},
    [18509]={15,"cloak",4,{sta=6,fire=12,shadow=12,crit=1,agi=-5}},
    [13966]={13,"trinket",3,{dodge=1,sta=-5}},
    [18531]={16,"staff",3,{armor=209,defense=6,sta=4}},
    [12935]={7,"robe",3,{armor=64,dodge=2,sta=-5}},
}

local slots = {
    "头部","颈部","肩部",false,"胸部","腰部","腿部","脚部","手腕","手部",
    "戒指 1","戒指 2","饰品 1","饰品 2","背部","主手","副手","远程",
}
local function candidate(e, key, slot, icon, name, quality, delta)
    local two = slot == 16 and icon == "staff"
    return {slot=slot, slotName=two and "双手" or slots[slot], key=key, icon=icon,
        from=e.worn[slot], to=name, quality=quality, delta=delta,
        locks=two and {16,17} or nil, breakSet=slot<=10 and slot~=2,
        warning=slot <= 10 and slot ~= 2 and "套装效果未计" or nil}
end

function GL.scan(profile)
    local e = examples[profile]
    if not e then return nil, "无此示例角色" end
    local data = {name=e.name, detail=e.detail, equippedCount=e.equippedCount or 16, items={},
        warnings={"预览使用示例角色及假设的属性差值，实际收益请在游戏中扫描。"}, pending=0, stats={level=60}}
    for k,v in pairs(e.stats) do data.stats[k]=v end
    for i,row in ipairs(e.bag) do
        data.items[i]=candidate(e,"0:"..i,row[1],row[2],row[3],row[4],row[5])
    end
    return data
end

function GL.targetItem(id,profile)
    local e,row = examples[profile],goals[id]
    if not e or not row then return {} end
    for _, gear in ipairs(GL.targets) do
        if gear.id == id then
            return {candidate(e,"target:"..id,row[1],row[2],gear.name,row[3],row[4])}
        end
    end
    return {}
end
