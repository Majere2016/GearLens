-- Exercise the production inventory adapter using the Forever API signatures.
local GL = {}
for _,file in ipairs({"Model","Scan","Planner"}) do
    assert(loadfile("GearLens/"..file..".lua"))("GearLens", GL)
end
local function near(x,y)
    assert(math.abs(x-y)<1e-6,tostring(x).." ~= "..tostring(y))
end
local class,level,form,inCombat = "WARRIOR",60,nil,false
local restricted = {}
function issecretvalue(v) return rawequal(v,restricted) end
function InCombatLockdown() return inCombat end
function UnitName() return "测试角色" end
function UnitClass() return "职业",class end
function UnitLevel() return level end
function UnitHealthMax() return 4800 end
function UnitPowerMax(unit,kind) assert(kind==0) return 6100 end
function UnitStat(unit,id) return 52,id*40,0,0 end
function GetShapeshiftFormID() return form end
function UnitArmor() return 2100,3150,2200,1050 end
function UnitDefenseSkill() return 300,37 end
function UnitResistance(unit,id) return 5,7,id*10,12 end
function GetDodgeChanceFromAttribute() return .04 end
function GetDodgeChance() return 13 end
function GetParryChance() return 11 end
function GetBlockChance() return 10 end
function GetShieldBlock() return 36 end
function GetSpellBonusHealing() return 328 end
function GetSpellBonusDamage(id) return id==5 and 402 or 262 end
function GetManaRegen() return 18,6 end
function UnitAttackPower() return 410,72,-23 end
function UnitRangedAttackPower() return 545,39,-12 end
function GetCritChance() return 7 end
function GetSpellCritChance() return 8 end
function GetRangedCritChance() return 9 end
function GetMeleeHaste() return 1 end
function GetRangedHaste() return 2,1 end
function UnitSpellHaste() return 5 end
function GetHitModifier() return 2 end
function GetRangedHitModifier() return 3 end
function GetSpellHitModifier() return 4 end
CR_HIT_MELEE,CR_HIT_RANGED,CR_HIT_SPELL = 6,7,8
function GetCombatRatingBonus(index) return index/2 end
function GetCombatRatingBonusForCombatRatingValue(index,rating) return rating/index end
function CanDualWield() return class=="WARRIOR" end

local db, bag, eq, requested, tips = {},{},{},{},{}
local function item(id,loc,attrs,classID,subID)
    db[id] = {loc="INVTYPE_"..loc,link="|Hitem:"..id..":0|h[test]|h",stats=attrs,
        class=classID or 4,sub=subID or 0}
    return db[id]
end
local function idOf(ref)
    return type(ref)=="number" and ref or tonumber(ref:match("item:(%d+)"))
end
item(1,"HEAD",{ITEM_MOD_STAMINA_SHORT=10,RESISTANCE0_NAME=130},4,1)
item(2,"HEAD",{ITEM_MOD_STAMINA_SHORT=17,RESISTANCE0_NAME=200,
    ITEM_MOD_HIT_RATING_SHORT=24,ITEM_MOD_CRIT_RATING_SHORT=14,ITEM_MOD_FIRE_RESISTANCE_SHORT=9},4,4)
item(3,"FINGER",{ITEM_MOD_STAMINA_SHORT=4}).category=7
item(4,"FINGER",{ITEM_MOD_STAMINA_SHORT=3})
item(5,"FINGER",{ITEM_MOD_STAMINA_SHORT=9}).category=7
item(6,"TRINKET",{ITEM_MOD_STAMINA_SHORT=11}).category=8
item(7,"TRINKET",{ITEM_MOD_STAMINA_SHORT=12}).category=8
item(8,"WEAPON",{ITEM_MOD_DAMAGE_PER_SECOND_SHORT=55,ITEM_MOD_STRENGTH_SHORT=10},2,4)
item(9,"SHIELD",{RESISTANCE0_NAME=600,ITEM_MOD_BLOCK_VALUE_SHORT=30},4,6)
item(10,"2HWEAPON",{ITEM_MOD_DAMAGE_PER_SECOND=80,ITEM_MOD_STRENGTH_SHORT=17},2,10)
item(11,"WEAPON",{ITEM_MOD_DAMAGE_PER_SECOND_SHORT=65,ITEM_MOD_ATTACK_POWER_SHORT=20},2,4)
item(12,"RANGED",{ITEM_MOD_DAMAGE_PER_SECOND_SHORT=40,ITEM_MOD_RANGED_ATTACK_POWER_SHORT=4},2,2)
item(13,"RANGED",{ITEM_MOD_DAMAGE_PER_SECOND_SHORT=57,ITEM_MOD_RANGED_ATTACK_POWER_SHORT=11},2,2)
item(14,"HEAD",{ITEM_MOD_STAMINA_SHORT=99}).level=61
item(15,"CLOAK",{ITEM_MOD_STAMINA=7,RESISTANCE2_NAME=8}).setID=11
tips[15] = {{leftText="+8 火焰抗性"},{leftText="+15 暗影抗性"},{leftText="使用：+25 冰霜抗性"}}
item(16,"ROBE",{ITEM_MOD_SPIRIT_SHORT=4,ITEM_MOD_SPELL_POWER_SHORT=20,
    ITEM_MOD_FROST_DAMAGE_DONE_SHORT=8, ITEM_MOD_SHADOW_DAMAGE_DONE_SHORT=12,
    ITEM_MOD_MANA_REGENERATION_SHORT=5,ITEM_MOD_SPELL_HEALING_DONE_SHORT=53},4,1)
item(17,"INVTYPE_NON_EQUIP_IGNORE",{})
item(18,"FINGER",{ITEM_MOD_STAMINA_SHORT=77})
item(19,"FINGER",{ITEM_MOD_STAMINA_SHORT=66}).broken=true
item(20,"WEAPON",{ITEM_MOD_ATTACK_POWER_SHORT=30},2,4)
item(21,"HEAD",{ITEM_MOD_STAMINA_SHORT=33},4,1)
item(22,"ROBE",{ITEM_MOD_STAMINA_SHORT=99},4,1)
tips[22]={{leftText="职业：法师，牧师"}}
item(23,"ROBE",{ITEM_MOD_STAMINA_SHORT=restricted},4,1)
item(24,"RANGEDRIGHT",{ITEM_MOD_DAMAGE_PER_SECOND_SHORT=39},2,19)

function GetInventoryItemLink(unit,slot) return db[eq[slot]] and db[eq[slot]].link end
function GetInventoryItemID(unit,slot) return eq[slot] end
NUM_BAG_SLOTS = 0
C_Container = {
    GetContainerNumSlots=function(b) assert(b==0) return #bag end,
    GetContainerItemID=function(b,i) return bag[i] end,
    GetContainerItemLink=function(b,i) return db[bag[i]] and db[bag[i]].link end,
    GetContainerItemDurability=function(b,i) return db[bag[i]].broken and 0 or 4 end,
}
C_Item = {
    RequestLoadItemDataByID=function(id) requested[id]=true end,
    GetItemInfoInstant=function(id) if db[id] then return id,"","",db[id].loc end end,
    GetItemInfo=function(ref)
        local id=idOf(ref)
        local d=db[id]
        if d then return "I"..id,d.link,4,67,d.level or 50,"","",1,d.loc,876,0,d.class,d.sub,0,0,d.setID end
    end,
    GetItemStats=function(link) return db[idOf(link)].stats end,
    GetItemUniquenessByID=function(id)
        if db[id].category then return true,"类别",1,db[id].category end
        return false
    end,
}
C_PlayerInfo = {CanUseItem=function(id) return id~=18 end}
C_TooltipInfo = {GetHyperlink=function(link) return {lines=tips[idOf(link)] or {}} end}
local function lookup(out,id,slot)
    for _,swap in ipairs(out.items) do
        if swap.to=="I"..id and (not slot or slot==swap.slot) then return swap end
    end
end

eq = {[1]=1,[11]=3,[12]=4,[16]=8,[17]=9,[18]=12}
bag = {2,5,6,7,10,11,13,14,15,17,19}
local out=assert(GL.scan("tank"))
assert(out.equippedCount==6 and out.pending==0 and out.name=="测试角色")
local s=out.stats
assert(s.defense==337 and s.armor==3150 and s.agi==80 and s.shield and s.blockValue==36)
assert(s.fire==20 and s.frost==40 and s.nature==30 and s.shadow==50 and s.arcane==60)
assert(s.ap==459 and s.rap==572 and s.mp5==30 and s.weaponDps==55 and s.rangedDps==40)
assert(s.dodgePerAgi==.05 and s.hit==5 and s.spellHit==8)
local head=lookup(out,2)
assert(head.delta.armor==70 and head.delta.fire==9 and head.delta.sta==7 and not head.delta.hp)
assert(head.delta.hit==4 and head.delta.spellHit==3 and head.delta.crit==1 and head.delta.spellCrit==1)
assert(lookup(out,5,11) and not lookup(out,5,12)) -- category already used in 11
assert(not lookup(out,14) and not lookup(out,19)) -- too high and broken
local cloak=lookup(out,15)
assert(cloak.warning and cloak.delta.fire==8 and cloak.delta.shadow==15 and not cloak.delta.frost)
local two=lookup(out,10)
assert(two.locks[2]==17 and two.delta.shieldCount==-1 and two.delta.armor==-600 and two.delta.str==7)
assert(two.delta.weaponDps==25 and lookup(out,11,17).delta.weaponDps==32.5)
local plan=GL.new("tank")
GL.load(plan,out,"bag")
GL.action(plan,"clear")
GL.toggle(plan,lookup(out,6,13))
GL.toggle(plan,lookup(out,6,14))
GL.toggle(plan,lookup(out,7,13))
assert(#plan.selected==1 and plan.selected[1].to=="I7")
GL.toggle(plan,lookup(out,11,17))
GL.toggle(plan,two)
assert(#plan.selected==2 and not plan.stats.shield and plan.stats.weaponDps==80)
assert(#GL.targetItem(1,"tank")==0 and #GL.targetItem(2,"tank")==0)
assert(GL.targetItem(29,"tank")==nil and requested[29])
assert(#GL.targetItem(18,"tank")==2 and GL.targetItem(18,"tank")[1].warning)
assert(#GL.targetItem(18,"heal")==0)
assert(#GL.targetItem(22,"tank")==0 and GL.targetItem(23,"tank")==nil)
function GetInventoryItemDurability(slot) return slot==1 and 0 or 30 end
assert(not lookup(assert(GL.scan("tank")),2))
GetInventoryItemDurability=nil
out=assert(GL.scan("ranged"))
assert(out.stats.crit==9 and out.stats.hit==6.5 and out.stats.haste==3)
assert(lookup(out,13).delta.rangedDps==17 and lookup(out,13).delta.rap==7)
class="PRIEST"
eq,bag = {[16]=10,[18]=24},{2,8,9,11,13,16,21}
out=assert(GL.scan("heal"))
assert(not out.stats.rangedDps)
assert(out.stats.haste==5 and out.stats.heal==328 and out.stats.spellCrit==8)
assert(not lookup(out,2) and not lookup(out,13) and not lookup(out,9) and not lookup(out,11,17))
assert(lookup(out,16).delta.heal==53 and lookup(out,16).delta.mp5==5 and lookup(out,16).delta.sp==32)
class="MAGE"
out=assert(GL.scan("caster"))
assert(out.stats.sp==402 and out.stats.school=="冰霜" and lookup(out,16).delta.sp==28)
assert(not lookup(out,8) and not lookup(out,11))
class,form="DRUID",8
out=assert(GL.scan("tank"))
assert(out.stats.bear and not out.stats.shield)
class,form="WARRIOR",nil
eq,bag = {[1]=99,[16]=8,[17]=11},{2,10,20,28}
out=assert(GL.scan("melee"))
assert(out.pending==2 and requested[28] and requested[99] and not lookup(out,2))
assert(out.stats.weaponDps==87.5 and not lookup(out,20))
near(lookup(out,10).delta.weaponDps,-7.5)

-- Deck regression: two distinct permanent enchants, one temporary oil.
local function enchanted(id,loc,attrs,line)
    local d=item(id,loc,attrs)
    d.link="|Hitem:"..id..":123:::::81|h[test]|h"
    tips[id]={{leftText="附魔："..line},{leftText="巫师之油（18分钟）"}}
    return d
end
enchanted(30,"2HWEAPON",{ITEM_MOD_SPELL_POWER_SHORT=90},"+65 法术强度")
enchanted(31,"2HWEAPON",{ITEM_MOD_SPELL_HEALING_DONE_SHORT=150,ITEM_MOD_SPELL_DAMAGE_DONE_SHORT=50},
    "治疗法术 +100， 伤害法术 +34")
enchanted(32,"CLOAK",{RESISTANCE0_NAME=48},"护甲 +60")
enchanted(33,"ROBE",{ITEM_MOD_STAMINA_SHORT=7},"+4 所有属性")
enchanted(34,"HEAD",{ITEM_MOD_STAMINA_SHORT=9},"耐力 +12").setID=8
enchanted(35,"HEAD",{ITEM_MOD_STAMINA_SHORT=12},"十字军").setID=8
item(36,"HEAD",{ITEM_MOD_STAMINA_SHORT=8})
eq,bag={[16]=30,[1]=34},{31,32,33,35,36}
out=assert(GL.scan("heal"))
local staff=lookup(out,31)
assert(staff.delta.heal==95 and staff.delta.sp==-71 and not staff.warning)
assert(lookup(out,32).delta.armor==108 and lookup(out,33).delta.sta==11 and lookup(out,33).delta.int==4)
assert(lookup(out,35).warning:find("附魔") and not lookup(out,35).breakSet)
assert(lookup(out,36).breakSet and lookup(out,36).delta.sta==-13)
local original,tooltip=C_Item.GetItemStats,C_TooltipInfo
function C_Item.GetItemStats(link)
    if link:find("item:30:123:::::81") then return {ITEM_MOD_SPELL_POWER_SHORT=155} end
    return original(link)
end
staff=lookup(assert(GL.scan("heal")),31)
assert(staff.delta.heal==95 and staff.delta.sp==-71 and not staff.warning)
C_Item.GetItemStats,C_TooltipInfo=original,nil
staff=lookup(assert(GL.scan("heal")),31)
assert(staff.delta.heal==60 and staff.delta.sp==-40 and staff.warning:find("附魔"))
C_TooltipInfo=tooltip
function UnitResistance() return 10,20,restricted,0 end
assert(GL.scan("tank").stats.fire==nil)
inCombat=true
requested={}
assert(GL.scan("tank")==nil and #GL.targetItem(31,"tank")==0 and not next(requested))
inCombat=false
function UnitHealthMax() return restricted end
assert(GL.scan("tank")==nil)
print("scan: player stats, inventory, targets, slot conflicts, cache and restrictions passed")
