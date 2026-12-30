local _, GL = ...
-- A plan only changes the local projection. No equip or inventory actions.
local function has(t, value)
    for _, v in ipairs(t or {}) do if v == value then return true end end
end

local function conflicts(a, b)
    if a.key and a.key == b.key then return true end
    for _, slot in ipairs(a.locks or {a.slot}) do
        if has(b.locks or {b.slot}, slot) then return true end
    end
    for _, id in ipairs(a.limits or {}) do
        if has(b.limits, id) then return true end
    end
    return false
end

local function sumDelta(selected, extra)
    local sum = {}
    local function add(item)
        for key, v in pairs(item.delta) do sum[key] = (sum[key] or 0) + v end
    end
    for _, item in ipairs(selected) do add(item) end
    if extra then add(extra) end
    return sum
end

local function project(s, selected, extra)
    local stats = GL.apply(s.data.stats, sumDelta(selected, extra), s.profile)
    return GL.simulate(stats, s.profile, s.options), stats
end

function GL.update(s)
    s.after, s.stats = project(s, s.selected)
    s.notices = {}
    local seen = {}
    local function note(str)
        if str and str ~= "" and not seen[str] then
            s.notices[#s.notices+1] = str
            seen[str] = true
        end
    end
    for _, list in ipairs({s.data.warnings or {}, s.before.warnings or {}, s.after.warnings or {}}) do
        for _, warning in ipairs(list) do note(warning) end
    end
    for _,item in ipairs(s.selected) do
        if item.breakSet then note("将替换套装部件，请核对套装奖励") end
        note(item.warning)
    end
end

-- Greedy by individual gain with a second simulation before accepting each swap.
-- Recompute from summed deltas, not by adding percentage gains.
function GL.recommend(s)
    s.selected = {}
    local best = s.before.score
    if best then
        for _, item in ipairs(s.items) do
            local allowed = item.gain and item.gain > 0 and not (item.breakSet and s.options.protect ~= false)
            for _, old in ipairs(s.selected) do
                if conflicts(old, item) then allowed = false; break end
            end
            if allowed then
                local trial = project(s, s.selected, item)
                if trial.score and trial.score > best then
                    best = trial.score
                    s.selected[#s.selected+1] = item
                end
            end
        end
    end
    GL.update(s)
end

function GL.toggle(s, item)
    for i, old in ipairs(s.selected) do
        if old == item then
            table.remove(s.selected, i)
            GL.update(s)
            return
        end
    end
    for i=#s.selected,1,-1 do
        if conflicts(s.selected[i], item) then table.remove(s.selected, i) end
    end
    s.selected[#s.selected+1] = item
    GL.update(s)
end

function GL.rank(s, keep)
    s.before = GL.simulate(s.data.stats, s.profile, s.options)
    for _, item in ipairs(s.items) do
        local trial = project(s, {}, item)
        local base = s.before.score
        item.gain = base and base > 0 and trial.score and (trial.score/base-1)*100 or nil
    end
    table.sort(s.items, function(a,b)
        if a.gain ~= b.gain then return (a.gain or -math.huge) > (b.gain or -math.huge) end
        if a.slot ~= b.slot then return a.slot < b.slot end
        return tostring(a.key) < tostring(b.key)
    end)
    s.page = 1
    if keep then GL.update(s) else GL.recommend(s) end
end

function GL.new(profile, options)
    return {profile=profile, options=options or {duration=180,overheal=20,school="fire",magic=30,level=63},
        page=1, selected={}, source="bag", items={}, noticePage=1}
end

function GL.load(s, data, source)
    s.source, s.data, s.only = source, data, false
    local level = data.stats.level or 60
    if not s.options.level or s.options.level<level or s.options.level>level+3 then
        s.options.level=level+3
    end
    s.pending, s.items = 0, {}
    if source == "bag" then
        for _, item in ipairs(data.items) do s.items[#s.items+1] = item end
    else
        for _, gear in ipairs(GL.targets) do
            if has(gear.profiles, s.profile) and (not gear.classes or has(gear.classes, data.stats.class)) then
                local list = GL.targetItem(gear.id, s.profile)
                if not list then s.pending = s.pending + 1 end
                for _, item in ipairs(list or {}) do
                    item.source = gear.source
                    s.items[#s.items+1] = item
                end
            end
        end
    end
    GL.rank(s)
end

GL.schools = {"fire","frost","nature","shadow","arcane"}
GL.schoolNames = {fire="火焰",frost="冰霜",nature="自然",shadow="暗影",arcane="奥术"}
local function cycle(t, v)
    for i, val in ipairs(t) do if val == v then return t[1+i%#t] end end
    return t[1]
end

function GL.action(s, action)
    local key, arg = action:match("^(%w+):?(.*)$")
    local o = s.options
    if key == "item" then
        local item = (s.only and s.selected or s.items)[tonumber(arg)]
        if item then GL.toggle(s, item) end
        if #s.selected==0 then s.only=false end
        if s.only then s.page=math.min(s.page,math.ceil(#s.selected/5)) end
    elseif key == "filter" then s.only=not s.only and #s.selected>0; s.page=1
    elseif key == "clear" then s.selected={}; s.only=false; s.page=1; GL.update(s)
    elseif key == "best" or key == "protect" then
        if key=="protect" then o.protect = not (o.protect~=false) end
        s.page=1
        GL.recommend(s)
        if #s.selected==0 then s.only=false end
    elseif key == "prev" then s.page=math.max(1,s.page-1)
    elseif key == "next" then s.page=math.max(1,math.min(math.ceil(#(s.only and s.selected or s.items)/5),s.page+1))
    elseif key == "info" then s.info=not s.info; s.noticePage=1
    elseif key == "more" then s.noticePage=s.noticePage+1
    elseif key == "source" then GL.load(s, s.data, arg)
    elseif key == "profile" or key == "refresh" then
        local profile = key == "refresh" and s.profile or arg
        local data, err = GL.scan(profile)
        if not data then return nil,err end
        s.profile = profile
        GL.load(s, data, s.source)
    else
        if key == "duration" then o.duration=tonumber(arg)
        elseif key == "level" then
            local level=s.data.stats.level or 60
            o.level = cycle({level,level+1,level+2,level+3},o.level)
        elseif key == "overheal" then o.overheal = cycle({0,10,20,30,40,50,60},o.overheal)
        elseif key == "magic" then o.magic = cycle({0,15,30,50,75,100},o.magic)
        elseif key == "school" then o.school = arg
        else return end
        -- Changing encounter parameters should preserve the player's manual choices.
        GL.rank(s, true)
    end
    return true
end
