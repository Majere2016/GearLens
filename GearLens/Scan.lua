-- Read-only, out-of-combat snapshot of the current character on Forever.
local _, GL = ...
local slots = {
    HEAD={1}, NECK={2}, SHOULDER={3}, CHEST={5}, ROBE={5}, WAIST={6}, LEGS={7}, FEET={8},
    WRIST={9}, HAND={10}, FINGER={11,12}, TRINKET={13,14}, CLOAK={15}, WEAPON={16,17},
    ["2HWEAPON"]={16}, WEAPONMAINHAND={16}, WEAPONOFFHAND={17}, HOLDABLE={17},
    SHIELD={17}, RANGED={18}, RANGEDRIGHT={18}, THROWN={18}, RELIC={18},
}
local slotNames = {
    "头部","颈部","肩部",false,"胸部","腰部","腿部","脚部","手腕","手部",
    "戒指 1","戒指 2","饰品 1","饰品 2","背部","主手","副手","远程",
}
local resistance = { [2]="fire", [3]="nature", [4]="frost", [5]="shadow", [6]="arcane" }
local schools = { PRIEST={6}, MAGE={5,3,7}, WARLOCK={6,3}, SHAMAN={4,3,5}, DRUID={4,7}, PALADIN={2} }
local schoolNames = { [2]="神圣", [3]="火焰", [4]="自然", [5]="冰霜", [6]="暗影", [7]="奥术" }

-- Do not compare, perform arithmetic on, or store restricted values.
local function checked(ok, ...)
    if not ok then return nil end
    if issecretvalue then
        for i = 1, select("#", ...) do
            if issecretvalue((select(i, ...))) then return nil end
        end
    end
    return ...
end
local function read(fn, ...)
    if type(fn) == "function" then return checked(pcall(fn, ...)) end
    return nil
end
local function readableTable(t)
    return type(t)=="table" and not (issecretvalue and issecretvalue(t))
        and not (issecrettable and issecrettable(t)) and (not canaccesstable or canaccesstable(t))
end
local function combat()
    return InCombatLockdown and InCombatLockdown() or read(UnitAffectingCombat,"player")
end
local function total(fn)
    local base, bonus, penalty = read(fn,"player")
    if base then return base + (bonus or 0) + (penalty or 0) end
end
local function hit(rating, modifier)
    local value, mod = read(GetCombatRatingBonus,rating), read(modifier)
    if value and mod then return value + mod end
end

local function player(profile)
    local localizedClass, class = read(UnitClass,"player")
    local s = { class=class, level=read(UnitLevel,"player"), hp=read(UnitHealthMax,"player"),
        mana=read(UnitPowerMax,"player",0), heal=read(GetSpellBonusHealing),
        ap=total(UnitAttackPower), rap=total(UnitRangedAttackPower),
        defense=total(UnitDefenseSkill), blockValue=read(GetShieldBlock),
        dodge=read(GetDodgeChance), parry=read(GetParryChance), block=read(GetBlockChance),
        spellCrit=read(GetSpellCritChance), spellHit=hit(CR_HIT_SPELL,GetSpellHitModifier),
    }
    local form = read(GetShapeshiftFormID)
    s.bear, s.cat = class == "DRUID" and (form == 5 or form == 8), class == "DRUID" and form == 1
    for i, key in ipairs({"str","agi","sta","int","spi"}) do
        local _, effective = read(UnitStat,"player",i)
        s[key] = effective
    end
    local dodge = read(GetDodgeChanceFromAttribute)
    if dodge and s.agi and s.agi > 0 then s.dodgePerAgi = dodge * 100 / s.agi end
    local _, armor = read(UnitArmor,"player")
    s.armor = armor
    for i,key in pairs(resistance) do
        -- Forever PaperDollFrame_SetResistance uses return 3, unlike old Classic.
        local _, _, effective = read(UnitResistance,"player",i)
        s[key] = effective
    end
    local _, casting = read(GetManaRegen)
    if casting then s.mp5 = casting * 5 end
    local school
    for _, i in ipairs(schools[class] or {2,3,4,5,6,7}) do
        local bonus = read(GetSpellBonusDamage,i)
        if bonus and (not s.sp or bonus > s.sp) then
            s.sp, s.school, school = bonus, schoolNames[i], i
        end
    end
    if profile == "ranged" then
        local base, quiver = read(GetRangedHaste)
        if base then s.haste = base + (quiver or 0) end
        s.crit, s.hit = read(GetRangedCritChance), hit(CR_HIT_RANGED,GetRangedHitModifier)
    else
        s.crit, s.hit = read(GetCritChance), hit(CR_HIT_MELEE,GetHitModifier)
        if profile == "heal" or profile == "caster" then
            s.haste = read(UnitSpellHaste,"player")
        else
            s.haste = read(GetMeleeHaste)
        end
    end
    return s, school, localizedClass
end

-- Prefer the current client conversion; level-60 fallback rates are approximate.
local function percent(amount, index, divisor)
    if not amount then return nil end
    local value = index and read(GetCombatRatingBonusForCombatRatingValue,index,amount)
    if value and value > 0 then return value end
    return amount / divisor
end
local function itemStats(raw,ctx)
    local function stat(key)
        return raw["ITEM_MOD_"..key.."_SHORT"] or raw["ITEM_MOD_"..key]
    end
    local ranged = ctx.profile == "ranged"
    local spell = ctx.profile == "caster" or ctx.profile == "heal"
    local suffix = ranged and "RANGED" or "MELEE"
    local function rating(name, kind, divisor)
        local key = name.."_"..kind
        local value = stat(key.."_RATING") or stat(name.."_RATING")
        return percent(value,_G["CR_"..key],divisor)
    end
    local a = {
        hp=stat("HEALTH"), mana=stat("MANA"), sta=stat("STAMINA"), spi=stat("SPIRIT"),
        str=stat("STRENGTH"), agi=stat("AGILITY"), int=stat("INTELLECT"),
        armor=raw.RESISTANCE0_NAME or stat("ARMOR") or stat("EXTRA_ARMOR"),
        defense=stat("DEFENSE_SKILL") or percent(stat("DEFENSE_SKILL_RATING") or stat("DEFENSE_RATING"),CR_DEFENSE_SKILL,1),
        dodge=percent(stat("DODGE_RATING"),CR_DODGE,12),
        parry=percent(stat("PARRY_RATING"),CR_PARRY,15),
        block=percent(stat("BLOCK_RATING"),CR_BLOCK,5), blockValue=stat("BLOCK_VALUE"),
        ap=stat("ATTACK_POWER"), rap=stat("RANGED_ATTACK_POWER") or stat("ATTACK_POWER"),
        heal=stat("SPELL_HEALING_DONE") or stat("SPELL_POWER"),
        sp=stat("SPELL_POWER") or stat("SPELL_DAMAGE_DONE"),
        mp5=stat("MANA_REGENERATION") or stat("MANA_REGEN"),
        hit=rating("HIT",suffix,10), spellHit=rating("HIT","SPELL",10),
        crit=rating("CRIT",suffix,14), spellCrit=rating("CRIT","SPELL",14),
        haste=rating("HASTE",spell and "SPELL" or suffix,10),
    }
    if ctx.stats.cat or ctx.stats.bear then
        local feral = stat("FERAL_ATTACK_POWER")
        if feral then a.ap = (a.ap or 0) + feral end
    end
    for i, key in pairs(resistance) do
        a[key] = raw["RESISTANCE"..i.."_NAME"] or stat(key:upper().."_RESISTANCE") or stat("SPELL_RESISTANCE_ALL_SCHOOLS")
        if ctx.school == i+1 then
            local bonus = stat(key:upper().."_DAMAGE_DONE")
            if bonus then a.sp = (a.sp or 0) + bonus end
        end
    end
    return a, stat("DAMAGE_PER_SECOND")
end

-- Static zhCN permanent enchants only. Keep oils and temporary buffs fixed.
local enchantKeys = {
    ["力量"]="str",["敏捷"]="agi",["智力"]="int",["精神"]="spi",["耐力"]="sta",
    ["全属性"]="str agi sta int spi",["所有属性"]="str agi sta int spi",
    ["护甲"]="armor",["生命值"]="hp",["生命"]="hp",["法力值"]="mana",["法力"]="mana",
    ["法术强度"]="heal sp",["法术伤害"]="sp",["伤害法术"]="sp",["攻击强度"]="ap rap",
    ["治疗"]="heal",["治疗法术"]="heal",["治疗效果"]="heal",["法术治疗"]="heal",
    ["所有抗性"]="fire frost nature shadow arcane",["全抗性"]="fire frost nature shadow arcane",
    ["防御技能"]="defense",["格挡值"]="blockValue",
}
for i,key in pairs(resistance) do enchantKeys[schoolNames[i+1].."抗性"] = key end
local function parseEnchant(text)
    local bonuses = {}
    text = text:gsub("%s+",""):gsub("，",","):gsub("、",","):gsub("(%d+)点","%1")
    for part in text:gmatch("[^,]+") do
        local name,amount = part:match("^(.-)%+(%d+)$")
        if not name then amount,name = part:match("^%+(%d+)(.+)$") end
        if not enchantKeys[name] then return nil end
        for key in enchantKeys[name]:gmatch("%S+") do
            bonuses[key] = (bonuses[key] or 0) + tonumber(amount)
        end
    end
    if next(bonuses) then return bonuses end
end

local function applyEnchant(item,ctx)
    local id = tonumber(item.link:match("item:%d+:(%d+)") or "")
    if not id or id == 0 then return end
    item.unknownEnchant = true
    local bonuses = item.enchant and parseEnchant(item.enchant)
    if not bonuses then return end
    -- Preserve all bonus IDs and random suffixes. Compare each native field
    -- against this exact item without its permanent enchant to avoid doubling.
    local bareLink = item.link:gsub("(item:%d+:)%d+",function(prefix) return prefix.."0" end,1)
    local raw = read(C_Item.GetItemStats,bareLink)
    if not readableTable(raw) then return end
    for _,value in pairs(raw) do
        if (issecretvalue and issecretvalue(value)) or type(value)~="number" or value~=value then return end
    end
    local bare = itemStats(raw,ctx)
    for key,bonus in pairs(bonuses) do
        local included = (item.stats[key] or 0) - (bare[key] or 0)
        if included ~= 0 and included ~= bonus then return end
    end
    for key,bonus in pairs(bonuses) do item.stats[key] = (bare[key] or 0) + bonus end
    item.unknownEnchant = nil
end

-- Some resistance and weapon entries are only present in the tooltip. Read
-- plain stat lines only, never a set bonus, chance-on-hit, or use effect.
local function tooltip(item,ctx)
    local data = read(C_TooltipInfo and C_TooltipInfo.GetHyperlink,item.link)
    if not readableTable(data) or not readableTable(data.lines) then return end
    for _,line in ipairs(data.lines) do
        local text = readableTable(line) and line.leftText
        if not (issecretvalue and issecretvalue(text)) and type(text) == "string" then
            text = text:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):match("^%s*(.-)%s*$")
            item.enchant = item.enchant or text:match("^附魔：(.+)") or text:match("^附魔:(.+)")
            if text == ITEM_UNIQUE_EQUIPPABLE or text == "唯一装备" or text == "Unique-Equipped" then
                item.limit = item.limit or ("item:"..item.id)
            end
            local classes = text:match("^职业：(.+)") or text:match("^职业:(.+)") or text:match("^Classes:(.+)")
            if classes and ctx.localizedClass and not classes:find(ctx.localizedClass,1,true) then
                item.wrongClass = true
            end
            local value, name = text:match("^%+?(%d+)%s*(.-)$")
            if value then
                for i,key in pairs(resistance) do
                    if name == _G["RESISTANCE"..i.."_NAME"] or name == schoolNames[i+1].."抗性" then
                        item.stats[key] = item.stats[key] or tonumber(value)
                    end
                end
                if name == RESISTANCE0_NAME or name == "护甲" then item.stats.armor = item.stats.armor or tonumber(value) end
                if name == "格挡" or name == "Block" then item.stats.blockValue = item.stats.blockValue or tonumber(value) end
            elseif item.weapon and not item.dps then
                item.dps = tonumber(text:match("^%(?每秒伤害%s*([%d.]+)") or text:match("^%(([%d.]+) damage per second%)$") or "")
            end
        end
    end
end

local function request(id)
    if id then read(C_Item.RequestLoadItemDataByID,id) end
end
local function loadItem(ctx,ref,id)
    local name, link, quality, _, minLevel, _, _, _, loc, icon, _, classID, subID, _, _, setID =
        read(C_Item.GetItemInfo,ref)
    if not name or not link then request(id) return nil end
    if type(ref) == "string" then link = ref end -- preserve enchant, suffix and bonus IDs
    loc = (loc or ""):gsub("^INVTYPE_","")
    if not slots[loc] then return false end
    local raw = read(C_Item.GetItemStats,link)
    if not readableTable(raw) then
        if not raw then request(id) end
        return nil
    end
    for _,value in pairs(raw) do
        if (issecretvalue and issecretvalue(value)) or type(value) ~= "number" or value ~= value then return nil end
    end
    local attrs,dps = itemStats(raw,ctx)
    local item = {name=name,id=id,link=link,quality=quality,icon=icon,loc=loc,stats=attrs,dps=dps,
        minLevel=minLevel,weapon=classID==2,armor=classID==4,subID=subID,setID=setID~=0 and setID}
    local unique, _, count, category = read(C_Item.GetItemUniquenessByID,id)
    if not category then category, count = read(C_Item.GetItemUniqueness,link) end
    if category and category > 0 and (count or 1) == 1 then
        item.limit = "cat:"..category
    elseif unique and (count or 1) == 1 then
        item.limit = "item:"..id
    end
    tooltip(item,ctx)
    applyEnchant(item,ctx)
    if item.loc == "SHIELD" then item.stats.shieldCount = 1 end
    return item
end

-- Maximum trainable Forever proficiencies. CanUseItem alone can return false
-- even on wearable armor, so flag that case for manual checking.
local armorCap = {WARRIOR=4,PALADIN=4,HUNTER=3,SHAMAN=3,ROGUE=2,DRUID=2,PRIEST=1,MAGE=1,WARLOCK=1}
local relicClass = {[7]="PALADIN",[8]="DRUID",[9]="SHAMAN"}
local weapons = {
    WARRIOR={0,1,2,3,4,5,6,7,8,10,13,15,16,18}, PALADIN={0,1,4,5,6,7,8},
    HUNTER={0,1,2,3,6,7,8,10,13,15,16,18}, ROGUE={0,2,3,4,7,13,15,16,18},
    SHAMAN={0,1,4,5,10,13,15}, DRUID={4,5,6,10,13,15}, PRIEST={4,10,15,19},
    MAGE={7,10,15,19}, WARLOCK={7,10,15,19},
}
local function allowed(item,s)
    if item.wrongClass or (item.minLevel or 0) > s.level or read(C_Item.IsEquippableItem,item.link) == false then return false end
    local class, sub = s.class, item.subID
    if item.loc == "SHIELD" and class ~= "WARRIOR" and class ~= "PALADIN" and class ~= "SHAMAN" then return false end
    if item.armor and sub and item.loc ~= "CLOAK" then
        local cap = armorCap[class] or 4
        if cap > 2 and s.level < 40 then cap = cap - 1 end
        if sub <= 4 and sub > cap then return false end
        if relicClass[sub] and relicClass[sub] ~= class then return false end
    elseif item.weapon and sub and weapons[class] then
        for _, id in ipairs(weapons[class]) do if id == sub then return true end end
        return false
    end
    return true
end

local function weaponDps(item,slot)
    if not item or not item.weapon then return 0 end
    if slot == 18 and item.subID == 19 then return nil end -- no RAP scaling on wands
    if item.dps then return item.dps * (slot == 17 and .5 or 1) end
end
local function add(delta,item,slot,sign)
    if not item then return end
    for k,v in pairs(item.stats) do delta[k] = (delta[k] or 0) + sign*v end
    local dps = weaponDps(item,slot)
    if dps and dps > 0 then
        local key = slot == 18 and "rangedDps" or "weaponDps"
        delta[key] = (delta[key] or 0) + sign*dps
    end
end

local function compare(ctx,item,slot,key)
    local eq = ctx.eq
    local two = item.loc == "2HWEAPON"
    local old, off = eq[slot], two and eq[17]
    if ctx.unknown[slot] or (two and ctx.unknown[17]) then return end
    if old and old.link == item.link then return end
    if slot == 17 then
        if ctx.unknown[16] or (eq[16] and eq[16].loc == "2HWEAPON") then return end
        if item.weapon and (not eq[16] or not read(CanDualWield)) then return end
    end
    if item.limit then
        for index,worn in pairs(eq) do
            if index ~= slot and not (two and index==17) and worn.limit == item.limit then return end
        end
    end
    if (slot == 18 and ctx.profile == "ranged") or (slot >= 16 and slot <= 17 and ctx.profile == "melee") then
        if not weaponDps(item,slot) or not weaponDps(old,slot) or not weaponDps(off,17) then
            ctx.noDps = true
            return
        end
    end
    local delta = {}
    add(delta,item,slot,1)
    add(delta,old,slot,-1)
    add(delta,off,17,-1)
    for k,v in pairs(delta) do if v == 0 then delta[k] = nil end end
    if not next(delta) then return end
    local notes = {}
    if item.checkUse then notes[#notes+1] = "请确认职业、技能要求" end
    if item.unknownEnchant or (old and old.unknownEnchant) or (off and off.unknownEnchant) then
        notes[#notes+1] = "附魔未能核实，仅计接口属性"
    end
    if item.setID or (old and old.setID) or (off and off.setID) then notes[#notes+1] = "套装效果未计" end
    if off then notes[#notes+1] = "替换主副手" end
    local from = old and old.name or "空"
    if off then from = from.." + "..off.name end
    return {slot=slot,slotName=two and "双手" or slotNames[slot],key=key,
        breakSet=(old and old.setID and old.setID~=item.setID) or (off and not not off.setID) or false,
        from=from,fromLink=old and old.link,to=item.name,link=item.link,icon=item.icon,
        quality=item.quality,delta=delta,warning=#notes>0 and table.concat(notes,"，") or nil,
        locks=two and {16,17} or nil,limits=item.limit and {item.limit} or nil}
end
local function candidates(ctx,item,key,out)
    if not item or not allowed(item,ctx.stats) then return end
    item.checkUse = read(C_PlayerInfo and C_PlayerInfo.CanUseItem,item.id) ~= true
    for _,slot in ipairs(slots[item.loc]) do
        local c = compare(ctx,item,slot,key)
        if c then out[#out+1] = c end
    end
end
local function idFrom(link)
    return link and tonumber(link:match("item:(%d+)"))
end

local last
function GL.scan(profile)
    last = nil
    if combat() then return nil,"战斗中暂停扫描，请脱战后重试" end
    if not C_Item or not C_Item.GetItemStats or not C_Container or not GetInventoryItemLink then
        return nil,"装备接口不可用，请确认无限服客户端版本"
    end
    local s,school,localizedClass = player(profile)
    if not s.level or s.level < 1 or not s.class or not s.hp or s.hp <= 0 then
        return nil,"角色数据不可用，请在载入完成且脱战后重试"
    end
    local ctx = {stats=s,school=school,profile=profile,localizedClass=localizedClass,eq={},unknown={},owned={}}
    local out = {stats=s,name=read(UnitName,"player") or "当前角色",equippedCount=0,items={},warnings={}}
    local function warn(text) out.warnings[#out.warnings+1] = text end
    local pending = 0
    for slot=1,18 do
        if slotNames[slot] then
            local link = read(GetInventoryItemLink,"player",slot)
            local id = idFrom(link) or read(GetInventoryItemID,"player",slot)
            if id then
                ctx.owned[id] = true
                out.equippedCount = out.equippedCount+1
                local item = link and loadItem(ctx,link,id)
                if item then
                    ctx.eq[slot] = item
                    if read(GetInventoryItemDurability,slot) == 0 then
                        ctx.unknown[slot] = true
                        warn(slotNames[slot].."装备已损坏，请修理后刷新")
                    end
                else
                    if not link then request(id) end
                    ctx.unknown[slot],pending = true,pending+1
                end
            end
        end
    end
    if not ctx.unknown[17] then s.shield = ctx.eq[17] ~= nil and ctx.eq[17].loc == "SHIELD" end
    local main,off = weaponDps(ctx.eq[16],16),weaponDps(ctx.eq[17],17)
    if main and off and not ctx.unknown[16] and not ctx.unknown[17] then s.weaponDps = main+off end
    if not ctx.unknown[18] then s.rangedDps = weaponDps(ctx.eq[18],18) end
    for bag=0, NUM_BAG_SLOTS or 4 do
        local count = read(C_Container.GetContainerNumSlots,bag)
        if not count then warn("背包 "..bag.." 暂不可读") end
        for index=1,count or 0 do
            local link = read(C_Container.GetContainerItemLink,bag,index)
            local id = idFrom(link) or read(C_Container.GetContainerItemID,bag,index)
            if id then
                ctx.owned[id] = true
                local _,_,_,loc = read(C_Item.GetItemInfoInstant,id)
                if not loc or slots[loc:gsub("^INVTYPE_","")] then
                    local item = link and loadItem(ctx,link,id)
                    if item == nil then
                        if not link then request(id) end
                        pending = pending+1
                    elseif item and read(C_Container.GetContainerItemDurability,bag,index) ~= 0 then
                        candidates(ctx,item,bag..":"..index,out.items)
                    end
                end
            end
        end
    end
    if pending>0 then warn(pending.." 件数据尚未加载，已跳过相关比较，请稍后刷新") end
    if ctx.noDps then warn("武器秒伤缺失，已跳过相关比较") end
    if s.class == "DRUID" and profile == "tank" and not s.bear then warn("切换至熊形态后刷新，查看熊坦面板") end
    if s.level ~= 60 then warn("属性换算按 60 级估算，当前等级的收益可能偏差较大") end
    if profile == "caster" and s.school then warn("本次比较固定使用"..s.school.."法术加成") end
    out.pending = pending
    last = ctx
    return out
end

-- Reuse the *same* equipped snapshot when comparing an external target.
function GL.targetItem(id,profile)
    if combat() or not last or last.profile ~= profile or last.owned[id] then return {} end
    local item = loadItem(last,id,id)
    if item == nil then return nil end
    local list = {}
    candidates(last,item,"target:"..id,list)
    return list
end
