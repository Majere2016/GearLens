local GL = {}
assert(loadfile("GearLens/Model.lua"))("GearLens", GL)
local function near(x, y)
    assert(math.abs(x - y) < 1e-6, tostring(x) .. " ~= " .. tostring(y))
end
local function sim(stats, role, opts)
    local r = GL.simulate(stats, role, opts)
    assert(#r.metrics == 6 and r.score == r.metrics[1].value)
    if r.score then
        assert(#r.series == 13 and r.series[1] == 0)
        for i = 2, 13 do assert(r.series[i] >= r.series[i - 1]) end
        if role ~= "tank" then
            near(r.score * ((opts and opts.duration) or 180), r.series[13])
            near(r.series[13], r.metrics[2].value)
        end
    else
        assert(#r.series == 0 and #r.warnings > 0)
    end
    return r
end

-- Raw deltas never apply a second bonus to stats already in the paper doll.
local priest = {level=60, class="PRIEST", hp=5000, mana=5000, sta=155, int=200, spi=290,
    heal=360, sp=220, spellCrit=10, spellHit=5, haste=0, mp5=50}
local after = GL.apply(priest, {sta=5, int=12, spellCrit=1, heal=46}, "heal")
near(after.hp, 5075)
near(after.mana, 5180)
near(after.spellCrit, 11 + 12 / 59.5)
near(after.heal, 406)
assert(priest.hp == 5000 and priest.heal == 360 and priest.int == 200)
near(GL.apply({hp=100,sta=18}, {sta=4}, "tank").hp, 132)
near(GL.apply({mana=100,int=22}, {int=-4}, "heal").mana, 68)
assert(GL.apply({}, {sta=8, hp=50}, "tank").hp == nil)

-- Cost is charged at cast start. Only completed casts count.
local caster = {level=60, class="PRIEST", mana=200, mp5=50, spellCrit=0, spellHit=0, haste=0, heal=0, sp=0}
local o = {base=100, cost=100, castTime=2, duration=12, overheal=25}
local r = sim(caster, "heal", o)
near(r.metrics[4].value, 3)  -- starts at 0, 2 and 10s
near(r.metrics[5].value, 4)
near(r.metrics[3].value, 300)
near(r.score, 225 / 12)
near(r.series[2], 0)
near(r.series[12], 150)
near(r.series[13], 225)
near(sim(caster, "caster", o).score, 3 * 83 / 12)
near(sim(GL.apply(caster,{spellHit=40}, "caster"), "caster", o).score, 300 / 12)
near(sim(caster, "heal", {overheal=100}).score, 0)
near(sim(GL.apply(caster,{mp5=200}, "heal"), "heal", o).score, 450 / 12)
near(sim(GL.apply(caster,{mp5=-50}, "heal"), "heal", o).score, 150 / 12)
assert(sim(priest, "heal").score < sim(after, "heal").score)
assert(sim(priest, "caster").score > sim(priest, "caster", {duration=300}).score)
assert(sim({mana=500, heal=0}, "heal").warnings[1])
assert(sim({mana=500, sp=0}, "caster").warnings[1])
assert(sim({mana=500}, "heal").score == nil)
assert(sim({mana=0, sp=20}, "caster").score == nil)

-- Cross-check the closed form against independent event-by-event depletion
-- and regeneration. Include samples on either side of a completed cast.
local function trace(mana, mp5, dt, duration)
    local t, casts, firstWait = 0, 0, nil
    local maxMana = mana
    if maxMana < 160 then return 0, 0 end
    while t <= duration do
        if mana < 160 - 1e-8 then
            firstWait = firstWait or t
            if mp5 == 0 then break end
            t = t + (160 - mana) * 5 / mp5
            mana = 160
        end
        t = t + dt
        mana = math.min(maxMana, mana - 160 + mp5 * dt / 5)
        if t <= duration + 1e-8 then casts = casts + 1 end
    end
    return casts, firstWait or duration
end
for _, mana in ipairs({159,160,431,3000}) do
    for _, mp5 in ipairs({0,50,100,319,320,360}) do
        for _, haste in ipairs({0,25,50}) do
            for _, duration in ipairs({1,4,15,60,180}) do
                local casts, uptime = trace(mana, mp5, 2.5/(1+haste/100), duration)
                local s = {mana=mana, mp5=mp5, haste=haste, heal=125, spellCrit=20}
                local check = sim(s,"heal",{duration=duration})
                near(casts, check.metrics[4].value)
                near(uptime, check.metrics[5].value)
            end
        end
    end
end

local hunter = {class="HUNTER", level=60, str=30, agi=200, armor=2100, ap=560, rap=700,
    crit=20, haste=0, hit=10, rangedDps=50, weaponDps=30}
local geared = GL.apply(hunter, {str=8, agi=10}, "ranged")
near(geared.ap, 578)
near(geared.rap, 720)
near(geared.armor, 2120)
near(geared.crit, 20 + 10 / 52.9)
near(sim(hunter, "ranged").score, (50+700/14)*1.2)
assert(sim(geared, "ranged").score > sim(hunter, "ranged").score)
assert(sim(geared, "melee").score > sim(hunter, "melee").score)
near(sim(GL.apply(hunter,{hit=5}, "melee"), "melee").score, sim(hunter, "melee").score)
assert(sim({class="WARRIOR",ap=300}, "melee").score == nil)
assert(sim({class="HUNTER",rap=300,rangedDps=0}, "ranged").score == nil)

local bear = {class="DRUID", level=60, hp=8000, sta=360, bear=true, armor=9000,
    defense=330, dodge=15, parry=0, block=0, fire=105, frost=0, nature=315, shadow=0, arcane=20}
local armor = GL.apply(bear, {armor=100, agi=10, defense=5}, "tank")
near(armor.armor, 9480)
near(armor.parry, 0)
near(armor.block, 0)
assert(sim(armor,"tank").score > sim(bear,"tank").score)
local fire = sim(bear, "tank", {magic=100})
near(fire.score, 8000 / 0.75)
near(fire.series[13], 180 * 1000 * 0.75)
near(sim(bear, "tank", {magic=100, school="nature"}).score, 32000)
near(sim(bear, "tank", {magic=100, school="shadow"}).score, 8000)
near(sim(GL.apply(bear, {nature=50}, "tank"), "tank", {magic=100, school="nature"}).score, 32000)
local pure = sim(bear, "tank", {magic=0})
near(sim(bear, "tank", {magic=0, school="arcane"}).score, pure.score)
near(sim(bear, "tank", {magic=30}).score, 1 / (0.7 / pure.score + 0.3 / fire.score))
assert(sim({hp=5000, armor=8000}, "tank").score == nil)
assert(sim({hp=5000, armor=8000}, "tank", {magic=0}).score > 0)
local war = {class="WARRIOR", level=60, str=149, hp=5000, armor=3500, defense=340,
    dodge=8, parry=8, shield=true, block=10, blockValue=60}
local unshield = GL.apply(war, {shieldCount=-1}, "tank")
assert(sim(war, "tank", {magic=0}).score > sim(unshield, "tank", {magic=0}).score)
near(GL.apply(war,{str=11},"tank").blockValue,61)
assert(unshield.shield == false and war.shield == true)

-- Prefer the client for physical mitigation, with a documented offline fallback.
C_PaperDollInfo = {GetArmorEffectiveness=function(a, level)
    assert(a == 9000 and level == 63)
    return 0.5
end}
near(sim(bear, "tank").metrics[3].value, 50)
issecretvalue = function(value) return value == 0.5 end
near(sim(bear, "tank").metrics[3].value, 100 * 9000 / (9000 + 400 + 85 * 63))
issecretvalue = nil
C_PaperDollInfo.GetArmorEffectiveness = function() error("unavailable") end
near(sim(bear, "tank").metrics[3].value, 100 * 9000 / (9000 + 400 + 85 * 63))
C_PaperDollInfo = nil
print("model: ok")
