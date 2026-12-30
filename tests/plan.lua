local GL = {}
for _, f in ipairs({"GearLens/Model","GearLens/Targets","GearLens/Planner","GearLens/View","preview/Fixtures"}) do
    assert(loadfile(f..".lua"))("GearLens", GL)
end
local s=GL.new("heal")
local function click(key)
    assert(GL.action(s,key))
    local view=GL.view(s)
    assert(#view>20)
    for _,v in ipairs(view) do
        assert(v.x>=0 and v.y>=0 and v.x+(v.w or 0)<=GL.width and v.y+(v.h or 0)<=GL.height)
        if v.kind=="text" then assert(not v.text:find("nil")) end
    end
end
for _,role in ipairs({"heal","caster","ranged","melee","tank"}) do
    click("profile:"..role)
    local defaultScore=s.after.score
    print(role, s.before.score,defaultScore)
    assert(defaultScore>s.before.score)
    click("clear")
    assert(s.after.score==s.before.score)
    click("best")
    assert(s.after.score==defaultScore)
    click("item:1")
    assert(s.after.score~=defaultScore)
    click("item:1")
    assert(s.after.score==defaultScore)
    for _,key in ipairs({"source:target","next","prev","clear","best","source:bag","duration:90","duration:300","duration:180","info","info"}) do click(key) end
end
click("magic")
for _,school in ipairs(GL.schools) do click("school:"..school) end
local a,b,c={slot=16,locks={16,17},delta={}},{slot=17,delta={}},{slot=13,delta={}}
click("clear")
GL.toggle(s,a);GL.toggle(s,c);GL.toggle(s,b)
assert(#s.selected==2 and s.selected[1]==c and s.selected[2]==b)
print("Plan and view OK")
local low=GL.new("tank")
local sample=GL.scan("tank")
sample.stats.level=28
GL.load(low,sample,"bag")
assert(low.options.level==31)
GL.action(low,"level")
assert(low.options.level==28)
for _,v in ipairs(low.selected) do assert(not v.breakSet) end
local kept=#low.selected
GL.action(low,"protect")
assert(#low.selected>=kept)
GL.action(low,"filter")
assert(low.only)
while #low.selected>0 do GL.action(low,"item:1") end
assert(not low.only and low.page==1)
print("Low-level targets, filters and set preservation OK")
