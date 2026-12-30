local addon, GL = ...
local window = CreateFrame("Frame", "GearLensWindow", UIParent)
window:Hide()
window:SetSize(GL.width,GL.height)
window:SetPoint("CENTER")
window:SetFrameStrata("DIALOG")
window:SetClampedToScreen(true)
window:SetMovable(true)
window:EnableMouse(true)
window:RegisterForDrag("LeftButton")
window:SetScript("OnDragStart",function(self) self:StartMoving() end)
window:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
table.insert(UISpecialFrames, "GearLensWindow")

local buffers = {box={},text={},icon={},line={},hit={}}
local state, revision, dispatch
local function rgb(hex)
    return tonumber(hex:sub(1,2),16)/255,tonumber(hex:sub(3,4),16)/255,tonumber(hex:sub(5,6),16)/255
end
local function help(self)
    local obj=self.entry
    if not obj.tip then return end
    GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
    if obj.link then GameTooltip:SetHyperlink(obj.link) end
    GameTooltip:AddLine(obj.tip,1,.87,.6,true)
    GameTooltip:Show()
end
local function make(kind)
    if kind=="text" then
        local t=window:CreateFontString(nil,"OVERLAY","GameFontNormal")
        t:SetWordWrap(false)
        t:SetShadowColor(0,0,0,.75)
        t:SetShadowOffset(1,-1)
        return t
    elseif kind=="line" then return window:CreateLine(nil,"ARTWORK")
    elseif kind=="hit" then
        local b=CreateFrame("Button",nil,window)
        local glow=b:CreateTexture(nil,"HIGHLIGHT")
        glow:SetAllPoints()
        glow:SetColorTexture(.97,.85,.6,.09)
        b:SetScript("OnClick",function(self) dispatch(self.entry.key) end)
        b:SetScript("OnEnter",help)
        b:SetScript("OnLeave",function() GameTooltip:Hide() end)
        return b
    end
    return window:CreateTexture(nil,kind=="box" and "BACKGROUND" or "ARTWORK")
end
local font=GameFontNormal:GetFont()
local layers={frame=-8,top=-7,pane=-7,selected=-6,active=-6,lit=-5,key=-5}
local function draw()
    local used={}
    if GameTooltip:IsShown() and GameTooltip:GetOwner() and GameTooltip:GetOwner():GetParent()==window then
        GameTooltip:Hide()
    end
    for _,e in ipairs(GL.view(state)) do
        local k=e.kind
        local list=buffers[k]
        local i=(used[k] or 0)+1
        used[k]=i
        local el=list[i] or make(k)
        list[i]=el
        if k=="line" then
            el:SetStartPoint("TOPLEFT",window,e.x,-e.y)
            el:SetEndPoint("TOPLEFT",window,e.x2,-e.y2)
            el:SetThickness(e.width)
            el:SetColorTexture(rgb(e.c))
        else
            el:ClearAllPoints()
            el:SetPoint("TOPLEFT",window,"TOPLEFT",e.x,-e.y)
            el:SetSize(e.w,e.h)
            if k=="text" then
                el:SetFont(font,e.size+(e.size<20 and 1 or 0),e.bold and "OUTLINE" or "")
                el:SetJustifyH(e.align)
                el:SetTextColor(rgb(e.c))
                el:SetText(e.text)
            elseif k=="box" then
                local layer=layers[e.style] or ((e.w<=3 or e.h<=3) and -2 or -4)
                el:SetDrawLayer("BACKGROUND",layer)
                el:SetColorTexture(rgb(e.c))
            elseif k=="icon" then
                local tex=e.id
                if type(tex)=="string" and not tex:find("[/\\]") then
                    tex="Interface\\AddOns\\"..addon.."\\Art\\"..tex
                end
                el:SetTexture(tex)
            else el.entry=e end
        end
        el:Show()
    end
    for k,list in pairs(buffers) do
        for i=(used[k] or 0)+1,#list do list[i]:Hide() end
    end
end
local function msg(t) print("|cffe7bc72GearLens|r  "..t) end
local function fit()
    window:SetScale(math.min(1,(UIParent:GetWidth()-12)/GL.width,(UIParent:GetHeight()-12)/GL.height))
end
local function update(key,retry)
    if key=="close" then window:Hide(); return end
    if InCombatLockdown() then window:Hide(); msg("请脱战后打开配装面板。"); return end
    revision=(revision or 0)+1
    local ticket=revision
    local ok,err=GL.action(state,key)
    if not ok then msg(err or "未能读取角色，请稍后重试。"); return end
    GearLensDB.profile=state.profile
    GearLensDB.options=state.options
    fit()
    draw()
    window:Show()
    -- Discard an outstanding retry after any manual change or close.
    if ((state.pending or 0)>0 or (state.data.pending or 0)>0) and (retry or 0)<2
        and (key=="refresh" or key:match("^source") or key:match("^profile")) then
        C_Timer.After(.8,function()
            if window:IsShown() and ticket==revision and not InCombatLockdown() then
                update("refresh",(retry or 0)+1)
            end
        end)
    end
end
dispatch=function(key) update(key) end
-- A movable launcher for handheld users, with no changes to game bindings.
local launcher=CreateFrame("Button","GearLensLauncher",UIParent)
launcher:SetSize(40,40)
launcher:SetMovable(true)
launcher:SetClampedToScreen(true)
launcher:RegisterForDrag("LeftButton")
launcher:SetFrameStrata("MEDIUM")
launcher:Hide()
local icon=launcher:CreateTexture(nil,"ARTWORK")
icon:SetAllPoints()
icon:SetTexture("Interface\\AddOns\\"..addon.."\\Art\\logo")
launcher:SetScript("OnEnter",function(self)
    GameTooltip:SetOwner(self,"ANCHOR_LEFT")
    GameTooltip:AddLine("配装透镜")
    GameTooltip:AddLine("点击打开，按住拖动。/glens icon 隐藏或显示。",1,1,1)
    GameTooltip:Show()
end)
launcher:SetScript("OnLeave",function() GameTooltip:Hide() end)
launcher:SetScript("OnDragStart",function(self) self:StartMoving() end)
launcher:SetScript("OnDragStop",function(self)
    self:StopMovingOrSizing()
    local x,y=self:GetCenter()
    GearLensDB.x=x/UIParent:GetWidth()
    GearLensDB.y=y/UIParent:GetHeight()
end)
local function positionIcon()
    launcher:ClearAllPoints()
    if GearLensDB.x and GearLensDB.y then
        launcher:SetPoint("CENTER",UIParent,"BOTTOMLEFT",GearLensDB.x*UIParent:GetWidth(),GearLensDB.y*UIParent:GetHeight())
    else
        launcher:SetPoint("TOPRIGHT",UIParent,"TOPRIGHT",-214,-211)
    end
    launcher:SetShown(not GearLensDB.hideIcon and not InCombatLockdown())
end
launcher:SetScript("OnClick",function()
    GameTooltip:Hide()
    if window:IsShown() then window:Hide() else state.info=false; dispatch("refresh") end
end)
local default = {PRIEST="heal",PALADIN="heal",SHAMAN="heal",MAGE="caster",WARLOCK="caster",
    DRUID="tank",HUNTER="ranged",WARRIOR="melee",ROGUE="melee"}
local valid={heal=true,caster=true,tank=true,melee=true,ranged=true}
window:RegisterEvent("PLAYER_LOGIN")
window:RegisterEvent("PLAYER_REGEN_DISABLED")
window:RegisterEvent("PLAYER_REGEN_ENABLED")
window:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
window:RegisterEvent("UPDATE_SHAPESHIFT_FORM")
window:RegisterEvent("PLAYER_LEAVING_WORLD")
window:SetScript("OnEvent",function(self,event)
    if event=="PLAYER_LOGIN" then
        GearLensDB=GearLensDB or {}
        local _,class=UnitClass("player")
        local role=valid[GearLensDB.profile] and GearLensDB.profile or default[class] or "caster"
        state=GL.new(role,GearLensDB.options)
        positionIcon()
        msg("点击小地图左下方的金色图标或输入 /glens 查看配装。")
    elseif event=="PLAYER_REGEN_ENABLED" then positionIcon()
    elseif event=="PLAYER_REGEN_DISABLED" or event=="PLAYER_LEAVING_WORLD" then
        if event=="PLAYER_REGEN_DISABLED" then launcher:Hide() end
        self:Hide()
    elseif self:IsShown() then
        revision=(revision or 0)+1
        local ticket=revision
        C_Timer.After(.3,function()
            if ticket==revision and window:IsShown() then dispatch("refresh") end
        end)
    end
end)
SLASH_GEARLENS1="/gearlens"
SLASH_GEARLENS2="/glens"
SlashCmdList.GEARLENS=function(arg)
    if not state then return end
    local key=arg:lower():match("^%s*(%w+)")
    if key=="icon" then
        GearLensDB.hideIcon=not GearLensDB.hideIcon
        positionIcon()
        return
    elseif key=="reset" then
        GearLensDB.x,GearLensDB.y,GearLensDB.hideIcon=nil,nil,nil
        positionIcon()
        window:ClearAllPoints()
        window:SetPoint("CENTER")
        state=GL.new(state.profile)
    elseif key=="dps" then key="caster"
    elseif window:IsShown() and not key then window:Hide(); return end
    state.info=false
    dispatch(valid[key] and ("profile:"..key) or "refresh")
end
