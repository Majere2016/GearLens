-- Local expectation model. See MODEL.md for units, templates and limits.
local _, GL = ...
local min, max, floor = math.min, math.max, math.floor
local function clamp(n, lo, hi) return min(hi, max(lo, n)) end
local function pct(n) return clamp(n, 0, 100) / 100 end
local function warn(r, message) r.warnings[#r.warnings + 1] = message end
local function metric(label, value, unit, decimals)
    return {label=label, value=value, unit=unit or "", decimals=decimals or 0}
end

-- Level-60 conversions. These apply ONLY to a change in equipment.
local agiPerCrit = {WARRIOR=20, PALADIN=19.8, HUNTER=52.9, ROGUE=29, PRIEST=20,
    SHAMAN=19.7, MAGE=19.5, WARLOCK=20, DRUID=20}
local intPerCrit = {PALADIN=59.9, HUNTER=60.6, PRIEST=59.5, SHAMAN=59.2,
    MAGE=59.5, WARLOCK=60.6, DRUID=59.9}
local twoAP = {WARRIOR=true, PALADIN=true, SHAMAN=true, DRUID=true}
local ranged = {HUNTER=true, ROGUE=true, WARRIOR=true}
local function poolDelta(old, delta)
    -- The first 20 points give one health/mana each. An unknown base attribute
    -- on an otherwise readable endgame character is assumed to stay above 20.
    if old == nil then return 15 * delta end
    return delta + 14 * (max(0, old + delta - 20) - max(0, old - 20))
end

function GL.apply(stats, delta, profile)
    local s = {}
    for k, v in pairs(stats) do s[k] = v end
    -- A missing total remains unknown. A delta alone cannot recover the total.
    local function add(k, change)
        if type(s[k]) == "number" then s[k] = s[k] + change end
    end
    for k, v in pairs(delta) do
        if type(v) == "number" and k ~= "armor" then add(k, v) end
    end
    local class, agi, str = s.class, delta.agi or 0, delta.str or 0
    local defenseBonus = 0.04 * (delta.defense or 0)
    add("hp", poolDelta(stats.sta, delta.sta or 0))
    if (stats.mana or 0) > 0 then add("mana", poolDelta(stats.int, delta.int or 0)) end
    if intPerCrit[class] then add("spellCrit", (delta.int or 0) / intPerCrit[class]) end
    if agiPerCrit[class] then add("crit", agi / agiPerCrit[class]) end
    add("ap", (twoAP[class] and 2 or 1) * str)
    if class == "ROGUE" or class == "HUNTER" or s.cat then add("ap", agi) end
    if ranged[class] then add("rap", agi * 2) end
    local armorFactor = s.bear and ((s.level or 60) >= 40 and 4.6 or 2.8) or 1
    add("armor", (delta.armor or 0) * armorFactor + agi * 2)
    add("dodge", defenseBonus + agi * (s.dodgePerAgi or 0))
    if (stats.parry or 0) > 0 then add("parry", defenseBonus)
    else s.parry = stats.parry end
    if (delta.shieldCount or 0) ~= 0 then s.shield = delta.shieldCount > 0 end
    if s.shield then
        if not stats.shield then
            s.block = 5 + 0.04 * ((s.defense or 0) - 5 * (s.level or 60)) + (delta.block or 0)
            if delta.blockValue then s.blockValue = delta.blockValue + floor((s.str or 0) / 20) end
        else
            add("block", defenseBonus)
            if stats.str then add("blockValue", floor(s.str / 20) - floor(stats.str / 20)) end
        end
    elseif s.shield == false then
        s.block, s.blockValue = 0, 0
    end
    for key, value in pairs(s) do
        if type(value) == "number" and value < 0 then s[key] = 0 end
    end
    return s
end

local function optional(r, value, label)
    if value ~= nil then return value end
    warn(r, "未读到" .. label .. "，两套均忽略该项")
    return 0
end

local function sample(r, duration, totalAt)
    for i = 0, 12 do r.series[i + 1] = totalAt(duration * i / 12) end
    return r.series[13]
end

local casterMiss, physicalMiss = {4, 5, 6, 17}, {5, 5.2, 5.4, 8}
local function landing(r, bonus, spell)
    local miss = (spell and casterMiss or physicalMiss)[r.gap + 1]
    return pct(100 - miss + optional(r, bonus, "命中加成"))
end

-- Closed form for completed casts at each sample. Mana is charged when
-- starting; a cast still in flight at the cutoff contributes nothing.
local function cast(r, s, o, heal)
    local power = s.sp
    if heal then power = s.heal end
    local raw, total, casts, sustain, hit
    if not power or not s.mana or s.mana <= 0 then
        warn(r, heal and "缺少治疗加成或法力值" or "缺少法术强度或法力值")
    else
        local cost = max(1, o.cost or (heal and 160 or 135))
        local base = max(0, o.base or (heal and 1100 or 600))
        local haste = max(0, optional(r, s.haste, "急速"))
        local dt = max(1, (o.castTime or 2.5) / (1 + haste / 100))
        local regen = max(0, optional(r, s.mp5, "五秒回蓝")) / 5
        local crit = pct(optional(r, s.spellCrit, "法术暴击"))
        hit = heal and 1 or landing(r, s.spellHit, true)
        local expected = (base + power * max(0, o.coefficient or 0.8)) * (1 + crit * 0.5) * hit
        local effective = heal and 1 - pct(o.overheal or 20) or 1
        local function completed(t)
            if s.mana < cost then return 0 end
            local byTime = floor(t / dt + 1e-9)
            local byMana = floor((s.mana + regen * max(0, t - dt)) / cost + 1e-9)
            return min(byTime, byMana)
        end
        local net = cost - regen * dt
        sustain = r.duration
        if s.mana < cost then
            sustain = 0
            warn(r, "法力上限不足一次施法")
        elseif net > 0 then
            local uninterrupted = 1 + floor((s.mana - cost) / net + 1e-9)
            sustain = min(r.duration, uninterrupted * dt)
        end
        casts = completed(r.duration)
        raw = expected * casts
        total = sample(r, r.duration, function(t) return completed(t) * expected * effective end)
        r.score = total / r.duration
    end
    local uptime = metric("连续施法", sustain, "秒", 1)
    if heal then
        r.metrics = {metric("有效 HPS", r.score, "", 1), metric("有效治疗", total),
            metric("原始治疗", raw), metric("施法次数", casts), uptime, metric("治疗加成", power)}
    else
        r.metrics = {metric("单体 DPS", r.score, "", 1), metric("总伤害", total),
            metric("命中率", hit and hit * 100, "%", 1), metric("法术暴击", s.spellCrit, "%", 1),
            metric("法术强度", power), uptime}
    end
end

local function weapon(r, s, isRanged)
    local ap, dps = s.ap, s.weaponDps
    if isRanged then ap, dps = s.rap, s.rangedDps end
    local hit = landing(r, s.hit, false)
    local total
    if not ap or not dps or (isRanged and dps <= 0) then
        warn(r, "缺少攻击强度或武器秒伤")
    else
        local haste = max(0, optional(r, s.haste, "急速"))
        local crit = pct(optional(r, s.crit, "暴击"))
        local dodge = isRanged and 0 or pct(5 + 0.5 * r.gap)
        r.score = (dps + ap / 14) * (1 + haste / 100) * max(0, hit - dodge) * (1 + crit)
        total = sample(r, r.duration, function(t) return t * r.score end)
    end
    r.metrics = {metric("单体 DPS", r.score, "", 1), metric("总伤害", total),
        metric("命中率", hit * 100, "%", 1), metric("暴击", s.crit, "%", 1),
        metric("攻击强度", ap), metric("武器秒伤", dps, "", 1)}
end

local schools = {fire="火焰", frost="冰霜", arcane="奥术", shadow="暗影", nature="自然"}
local function mitigation(r, armor)
    if not armor then return nil end
    local native = C_PaperDollInfo and C_PaperDollInfo.GetArmorEffectiveness
    if native then
        local ok, value = pcall(native, armor, r.enemy)
        if ok and not (issecretvalue and issecretvalue(value)) and type(value) == "number"
            and value >= 0 and value <= 1 then return min(value, 0.75) end
    end
    warn(r, "护甲减伤使用经典公式近似")
    return min(0.75, armor / (armor + 400 + 85 * r.enemy))
end

-- One attack table: misses and avoidance preempt blocks, crits and crushes.
local function physicalTaken(r, s, dr, avoidance, level)
    local defense = s.defense or level * 5
    if not s.defense then warn(r, "防御技能未读取，按等级乘 5 估算") end
    local diff = r.enemy * 5 - defense
    local landed = max(0, 1 - pct(5 - diff * 0.04) - pct(avoidance))
    local normalDamage = 1 - dr
    local block, absorb = 0, 0
    if s.shield then
        if s.block and s.blockValue then
            block = min(landed, pct(s.block))
            absorb = min(normalDamage, s.blockValue / 2000)
        else
            warn(r, "缺少格挡数据，未计格挡")
        end
    end
    local crit = min(landed - block, pct(5 + diff * 0.04))
    local crushDiff = r.enemy * 5 - min(defense, level * 5)
    local crush = crushDiff >= 15 and pct(2 * crushDiff - 15) or 0
    crush = min(landed - block - crit, crush)
    return (landed + crit + 0.5 * crush) * normalDamage - block * absorb
end

local function tank(r, s, o, level)
    local school = schools[o.school] and o.school or "fire"
    local magic, resist = pct(o.magic or 30), s[school]
    local dr = mitigation(r, s.armor)
    local avoidance
    if s.dodge and s.parry then avoidance = s.dodge + s.parry end
    if not s.hp or s.hp <= 0 or (magic < 1 and not dr) or (magic > 0 and not resist) then
        warn(r, "缺少生命、护甲或所选抗性")
    else
        local taken = 0
        if magic < 1 then
            local avoid = optional(r, s.dodge, "躲闪") + optional(r, s.parry, "招架")
            taken = (1 - magic) * physicalTaken(r, s, dr, avoid, level)
        end
        if magic > 0 then
            local resisted = clamp(0.75 * resist / (5 * r.enemy), 0, 0.75)
            taken = taken + magic * (1 - resisted)
        end
        if taken > 0 then
            r.score = s.hp / taken
            local dtps = taken * max(0, o.incoming or 1000)
            sample(r, r.duration, function(t) return t * dtps end)
        else
            warn(r, "预计承伤为零，无法估算平均有效生命")
        end
    end
    r.metrics = {metric("平均有效生命", r.score), metric("护甲", s.armor),
        metric("物理减伤", dr and dr * 100, "%", 1), metric("防御技能", s.defense),
        metric("躲闪+招架", avoidance, "%", 1), metric(schools[school] .. "抗性", resist)}
end

function GL.simulate(stats, profile, options)
    local s, o = stats or {}, options or {}
    local level = s.level or 60
    local r = {series={}, warnings={}, duration=clamp(o.duration or 180, 1, 3600),
        enemy=max(1, floor(o.level or 63))}
    r.gap = clamp(r.enemy - level, 0, 3)
    if level ~= 60 then warn(r, "使用 60 级模板，低等级仅供参考") end
    if profile == "heal" or profile == "caster" then
        cast(r, s, o, profile == "heal")
    elseif profile == "melee" or profile == "ranged" then
        weapon(r, s, profile == "ranged")
    elseif profile == "tank" then
        tank(r, s, o, level)
    else
        error("Unknown profile: " .. tostring(profile))
    end
    return r
end
