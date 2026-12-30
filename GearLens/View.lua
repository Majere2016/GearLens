-- A single view shared by the native frame and the optional offline demo.
-- Coordinates are measured in UIParent units from the upper left.
local _, GL = ...
GL.width, GL.height = 1000, 672
local gold, cream, white, dim = "e7bc72","ffe1a2","ecf2fb","9aadc1"
local line, thin, bg, pane = "344556","243344","0b121d","111e2c"
local good, bad, old = "60e4b7","ff948c","9eb6d6"
local accent = {heal=good, tank="77c1ff", caster="c8a5ff", melee="ffa778", ranged="b6dd83"}
local qualities = {[2]="65da83",[3]="69b7ff",[4]="cd95ff",[5]="ffb366"}
local classes = {DRUID="德鲁伊",PRIEST="牧师",MAGE="法师",HUNTER="猎人",WARLOCK="术士",SHAMAN="萨满祭司",WARRIOR="战士",ROGUE="潜行者",PALADIN="圣骑士"}
local deltaNames = {armor="护甲",hp="生命",mana="法力",heal="治疗",sp="法强",ap="攻强",rap="远程攻强",
    sta="耐力",int="智力",spi="精神",agi="敏捷",str="力量",mp5="五秒回蓝",crit="暴击%",spellCrit="法暴%",
    hit="命中%",spellHit="法术命中%",dodge="躲闪%",parry="招架%",block="格挡%",haste="急速%",defense="防御",
    weaponDps="武器秒伤",rangedDps="远程秒伤",fire="火抗",nature="自然抗",shadow="暗抗",arcane="奥抗",frost="冰抗",
    blockValue="格挡值",shieldCount="盾牌"}
local function format(n,d)
    if not n then return "—" end
    local str=string.format("%."..(d or 0).."f",n)
    local a,b=str:match("^(%-?%d+)(.*)$")
    return a:reverse():gsub("(%d%d%d)","%1,"):reverse():gsub("^,",""):gsub("^%-,","-")..b
end
local function sign(n,d)
    if not n then return "—" end
    if math.abs(n) < 0.5*10^(-d) then return "0" end
    return (n>0 and "+" or "")..format(n,d)
end
local function percent(n)
    return n and sign(n,2).."%" or "—"
end
local function mood(n)
    return not n and dim or (n>0.00001 and good or (n< -0.00001 and bad or dim))
end
local function itemTip(item)
    local parts = {}
    for k,v in pairs(item.delta) do
        if v ~= 0 then parts[#parts+1]=(deltaNames[k] or k).." "..sign(v, v%1==0 and 0 or 2) end
    end
    table.sort(parts)
    local text = item.to.."  ·  "..item.slotName.."\n替换 "..item.from
    if item.source then text=text.."\n"..item.source end
    if item.breakSet then text=text.."\n将替换套装部件，自动推荐可避开" end
    if #parts>0 then text=text.."\n"..table.concat(parts,"   ") end
    return text.."\n单件收益 "..percent(item.gain)..(item.warning and "\n"..item.warning or "")
end
local function pageNotes(s)
    local list={
        GL.preview and "离线示例用虚拟角色和属性差值，游戏内读取本人装备。"
            or "数据来自最近一次扫描。更换装备、形态或增益后请刷新。",
        "左侧为单件相对当前装备的变化。右侧重算全部已选装备。",
        "推荐组合按单件收益依次尝试，跳过冲突与不再提升的装备。",
        "仅计静态属性，未还原套装触发、天赋循环、主动饰品和走位。",
        "本插件只提供建议，不会自动换装。掉落目标需另行获取。",
    }
    if s.profile=="tank" then
        list[#list+1]="平均有效生命按混合承伤估算，含闪避期望，不能当作单击上限。"
        list[#list+1]="点下方抗性可切换伤害类型。累计承伤按每秒 1,000 点原始伤害。"
    elseif s.profile=="heal" or s.profile=="caster" then
        list[#list+1]=s.profile=="heal" and "单体治疗模板，每次 1100 + 80% 治疗加成，耗蓝 160。"
            or "单体法术模板，每次 600 + 80% 法术强度，耗蓝 135。"
        list[#list+1]="基础读条 2.5 秒，满蓝开始，按五秒回蓝，暴击按 1.5 倍。"
    else
        list[#list+1]="物理模板只估算基础武器攻击，未加入技能、护甲与宠物伤害。"
    end
    for _,str in ipairs(s.notices) do list[#list+1]=str end
    return list
end

function GL.view(s)
    local out={}
    local function put(obj) out[#out+1]=obj end
    local function box(x,y,w,h,c,style)
        put({kind="box",x=x,y=y,w=w,h=h,c=c,style=style})
    end
    local function label(x,y,w,h,str,size,c,align,bold)
        put({kind="text",x=x,y=y,w=w,h=h,text=tostring(str),size=size,c=c or white,align=align or "LEFT",bold=bold})
    end
    local function art(x,y,w,id)
        put({kind="icon",x=x,y=y,w=w,h=w,id=id or 134400})
    end
    local function hit(x,y,w,h,key,title,tip,link)
        put({kind="hit",x=x,y=y,w=w,h=h,key=key,title=title,tip=tip,link=link})
    end
    local function path(x,y,x2,y2,c,width)
        put({kind="line",x=x,y=y,x2=x2,y2=y2,c=c,width=width})
    end
    local function border(x,y,w,h,c)
        box(x,y,w,1,c); box(x,y+h-1,w,1,c)
        box(x,y+1,1,h-2,c); box(x+w-1,y+1,1,h-2,c)
    end
    local function button(x,y,w,h,title,key,on,tip)
        box(x,y,w,h,on and "3b3021" or "172638",on and "lit" or "key")
        border(x,y,w,h,on and "b68a49" or "384d62")
        label(x,y,w,h,title,14,on and cream or "c5d4e4","CENTER",on)
        hit(x,y,w,h,key,title,tip)
    end
    local p,o = s.profile,s.options
    local heal,tank=p=="heal",p=="tank"
    local dps=not heal and not tank
    local a=accent[p]
    local data,base,after=s.data,s.before,s.after
    local diff=base.score and base.score>0 and after.score and (after.score/base.score-1)*100 or nil
    box(0,0,1000,672,bg,"frame")
    border(0,0,1000,672,"a08352"); border(4,4,992,664,"534432")
    box(6,6,988,62,"131e2c","top")
    box(5,68,990,1,"665338")
    for _,x in ipairs({5,963}) do
        box(x,4,32,2,gold); box(x,666,32,2,gold)
    end
    art(21,13,48,"logo")
    label(79,13,180,30,"配装透镜",21,cream,nil,true)
    label(80,41,180,17,"G E A R L E N S",11,gold)
    local tabs={{"heal","治疗",heal},{"caster","输出",dps},{"tank","坦克",tank}}
    for i,t in ipairs(tabs) do
        local x=313+(i-1)*124
        if t[3] then
            box(x,7,118,61,"1f3040","active")
            box(x,66,118,2,gold)
        end
        art(x+19,24,26,t[1])
        label(x+53,13,64,49,t[2],17,t[3] and cream or "c0cddb",nil,true)
        hit(x,7,118,61,"profile:"..(i==2 and dps and p or t[1]),t[2],"切换模板并重新扫描")
    end
    if GL.preview then
        label(693,16,78,39,"离线示例",14,dim,"CENTER")
    else
        label(693,16,78,39,"无限服",14,dim,"CENTER")
    end
    if not s.info then
        button(776,21,125,32,o.protect~=false and "保留套装  开" or "保留套装  关","protect",o.protect~=false,"开启时，自动推荐保留身上已识别的套装部件。手动试换不受限制。切换将重算组合。")
    end
    label(909,14,38,44,"?",22,gold,"CENTER")
    hit(909,14,38,44,"info","模拟说明")
    label(948,14,38,44,"×",25,cream,"CENTER")
    hit(948,14,38,44,"close","关闭")
    if s.info then
        local notes=pageNotes(s)
        local pages=math.ceil(#notes/11)
        local page=(s.noticePage-1)%pages+1
        label(39,90,800,35,"模拟说明    /    "..page.." · "..pages,22,cream)
        for i=1,11 do
            local n=(page-1)*11+i
            if notes[n] then label(40,122+i*36,920,35,"·  "..notes[n],16,n>7 and gold or white) end
        end
        if pages>1 then button(700,595,115,38,"下一页","more") end
        button(830,595,128,38,"返回配装","info",true)
        return out
    end
    -- Encounter controls
    local stats=data.stats
    label(27,78,239,27,data.name.."  ·  "..(stats.level or "?").." 级",17,white,nil,true)
    local model=({heal="单体治疗",caster=(stats.school or "法术").."单体",tank="混合承伤",melee="近战普攻",ranged="远程普攻"})[p]
    local detail=data.detail or ((classes[stats.class] or stats.class).." · "..model.." · 已穿戴 "..data.equippedCount.." 件")
    label(27,105,244,21,detail,13,dim)
    if dps then
        for i,t in ipairs({{"caster","法术"},{"melee","近战"},{"ranged","远程"}}) do
            button(274+(i-1)*57,87,55,32,t[2],"profile:"..t[1],p==t[1])
        end
    elseif heal then
        button(291,87,151,32,"过量治疗  "..o.overheal.."%  >","overheal",false,"点击循环调整过量治疗占比")
    else
        button(276,87,166,32,GL.schoolNames[o.school].."伤害  "..o.magic.."%  >","magic",false,"点击调整魔法占比，下方选择抗性")
    end
    button(455,87,112,32,"目标 "..o.level.." 级  >","level",false,"切换目标等级")
    label(582,87,77,32,"战斗时长",14,dim,"CENTER")
    for i,sec in ipairs({90,180,300}) do
        button(666+(i-1)*71,87,69,32,sec.." 秒","duration:"..sec,sec==o.duration)
    end
    button(891,87,83,32,"刷新","refresh",false,"重新读取装备并生成推荐，清除手动选择")
    -- Gear pane
    box(22,138,409,481,pane,"pane");border(22,138,409,481,line)
    for i,source in ipairs({"bag","target"}) do
        local x=32+(i-1)*99
        local on=source==s.source
        local title=i==1 and "背包装备" or "掉落目标"
        label(x,139,96,47,title,16,on and cream or dim,"CENTER",true)
        if on then box(x+12,184,72,2,gold) end
        hit(x,139,96,48,"source:"..source,title,i==1 and "仅比较背包内可换装备" or "按职业查看尚未持有的装备和出处")
    end
    local rows=s.only and s.selected or s.items
    button(243,148,99,29,s.only and "显示全部" or ("已选 "..#s.selected.." 件"),"filter",s.only,"点击只看已选装备，再点显示全部")
    label(343,141,72,44,"单件收益",13,dim,"RIGHT")
    box(23,186,407,1,line)
    if #rows==0 then
        label(35,303,382,40,s.pending>0 and "正在读取物品数据" or "暂无可比较的装备",18,white,"CENTER")
        label(35,345,382,28,s.source=="bag" and "可切换到「掉落目标」查看获取途径" or "已持有、不可穿戴或属性相同的装备会跳过",14,dim,"CENTER")
        button(143,404,165,36,s.source=="bag" and "查看掉落目标" or "重新读取",s.source=="bag" and "source:target" or "refresh",true)
    end
    for i=1,5 do
        local n=(s.page-1)*5+i
        local item=rows[n]
        if item then
            local y=188+(i-1)*72
            local selected=false
            for _,v in ipairs(s.selected) do if item==v then selected=true end end
            local c=qualities[item.quality] or white
            if selected then box(23,y,407,71,"162a36","selected");box(23,y,3,71,a) end
            box(34,y+71,385,1,thin)
            border(41,y+14,44,44,c)
            art(43,y+16,40,item.icon)
            label(98,y+8,207,28,item.to,16,c,nil,true)
            label(98,y+35,296,26,item.slotName.."  ·  "..(item.source or ("替换 "..item.from)),13,dim)
            label(296,y+7,87,29,percent(item.gain),15,mood(item.gain),"RIGHT",true)
            box(393,y+25,20,20,selected and "183e3d" or bg)
            border(393,y+25,20,20,selected and good or "53677d")
            if selected then art(394,y+26,18,"check") end
            hit(24,y,406,70,"item:"..n,item.to,itemTip(item),item.link)
        end
    end
    local pages=math.max(1,math.ceil(#rows/5))
    button(39,565,134,37,"推荐组合","best",true,"按收益尝试无冲突的组合")
    button(182,565,80,37,"清空","clear")
    label(314,565,66,37,s.page.." / "..pages,14,dim,"CENTER")
    button(282,565,32,37,"<","prev")
    button(381,565,32,37,">","next")
    -- Comparison and timeline
    box(445,138,533,481,pane,"pane");border(445,138,533,481,line)
    local title=base.metrics[1].label
    label(465,150,222,24,"当前  ·  "..title,14,old)
    label(665,150,210,24,"换装后  ·  "..title,14,a)
    local dec=base.metrics[1].decimals
    label(463,174,154,50,format(base.score,dec),32,white,nil,true)
    label(618,176,44,44,"→",24,dim)
    label(664,174,161,50,format(after.score,dec),32,a,nil,true)
    local fc=mood(diff)
    box(832,179,125,37,fc==good and "133935" or (fc==bad and "402734" or "223346"))
    label(833,179,123,37,percent(diff),20,fc,"CENTER",true)
    box(465,231,492,1,line)
    label(465,240,242,25,heal and "累计有效治疗" or (tank and "累计承伤  ·  越低越好" or "累计伤害"),15,white,nil,true)
    box(778,251,21,3,old);label(805,240,48,25,"当前",13,old)
    box(861,251,21,3,a);label(888,240,72,25,"换装后",13,a)
    local top=math.max(base.series[13] or 0,after.series[13] or 0)
    if top>0 then
        local h=tank and 78 or 98
        local x,y,w=521,277+h,426
        for i=0,2 do
            local yy=y-h*i/2
            box(x,yy,w,1,line)
            label(455,yy-10,57,20,i==0 and "0" or format(top*i/2/1000,1).."k",12,dim,"RIGHT")
        end
        for i=0,4 do
            label(x+w*i/4-28,y+3,56,22,format(o.duration*i/4,(o.duration*i)%4==0 and 0 or 1).."s",12,dim,"CENTER")
        end
        for index,series in ipairs({base.series,after.series}) do
            local c=index==1 and old or a
            for i=1,#series-1 do
                local x1,x2=x+w*(i-1)/12,x+w*i/12
                local y1,y2=y-h*series[i]/top,y-h*series[i+1]/top
                path(x1,y1,x2,y2,c,index==1 and 2 or 3)
                if i==12 then box(x2-3,y2-3,6,6,c) end
            end
        end
    else
        label(465,278,490,64,s.notices[1] or "暂无可绘制数据",14,gold,"CENTER")
    end
    local start=tank and 385 or 408
    box(465,start,492,27,"1a2a3b")
    for i,k in ipairs({"模拟指标","当前","换装后","变化"}) do
        label(({475,603,727,849})[i],start,i==1 and 120 or 98,27,k,13,dim,i==1 and "LEFT" or "RIGHT")
    end
    for i=2,6 do
        local b,t=base.metrics[i],after.metrics[i]
        local step=tank and 30 or 34
        local yy=start+28+(i-2)*step
        local function shown(m)
            return m.value and tonumber(string.format("%."..m.decimals.."f",m.value))
        end
        local change=b.value and t.value and shown(t)-shown(b) or nil
        local function val(m)
            if not m.value then return "—" end
            if tank and i==6 then
                local resisted=math.min(75,m.value*15/o.level)
                return format(m.value).." ("..format(resisted,1).."%)"
            end
            return format(m.value,m.decimals)..m.unit
        end
        label(475,yy,124,step,tank and i==6 and b.label.." / 抵抗" or b.label,14,"c4d0df")
        label(598,yy,103,step,val(b),14,old,"RIGHT")
        label(719,yy,106,step,val(t),14,white,"RIGHT",true)
        local deltaText="—"
        if change then deltaText=math.abs(change)<0.00001 and "0" or sign(change,t.decimals)..(t.unit=="%" and " 个百分点" or t.unit) end
        label(831,yy,116,step,deltaText,14,mood(change),"RIGHT")
        if i<6 then box(465,yy+step,492,1,thin) end
    end
    if tank then
        for i,key in ipairs(GL.schools) do
            button(465+99*(i-1),570,95,34,GL.schoolNames[key].." "..format(s.stats[key]),"school:"..key,o.school==key,"切换伤害类型，数值为换装后抗性")
        end
    end
    local notice=GL.preview and "示例属性与装备差值  ·  点击装备试换，悬停查看属性" or "只模拟，不会替你换装  ·  仅计静态属性，套装特效未计"
    if #s.selected>0 and not GL.preview then notice="模型估算  ·  未计套装、主动效果与完整循环  ·  点击已选件数查看推荐清单" end
    if s.pending>0 then notice=s.pending.." 件目标待加载，请稍后刷新"
    elseif not GL.preview and #s.notices>0 then notice=s.notices[1].."  ·  详见模拟说明" end
    label(27,627,758,32,notice,13,dim)
    label(771,626,199,34,"模拟说明"..(#s.notices>0 and " ("..#s.notices..")" or "").."  >",14,gold,"RIGHT")
    hit(775,626,199,34,"info","模拟说明")
    return out
end
