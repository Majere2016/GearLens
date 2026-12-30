-- Browser bridge for the flat display list. No character data or game APIs.
local function json(v)
    if type(v)=="string" then
        return '"'..v:gsub('\\','\\\\'):gsub('"','\\"'):gsub('\n','\\n'):gsub('\r','\\r'):gsub('\t','\\t')..'"'
    end
    return tostring(v)
end
local state=GL.new("heal")
return function(_,key)
    assert(GL.action(state,key))
    local out={}
    for i,obj in ipairs(GL.view(state)) do
        local kv={}
        for k,v in pairs(obj) do kv[#kv+1]=json(k)..":"..json(v) end
        out[i]="{"..table.concat(kv,",").."}"
    end
    return "["..table.concat(out,",").."]"
end
