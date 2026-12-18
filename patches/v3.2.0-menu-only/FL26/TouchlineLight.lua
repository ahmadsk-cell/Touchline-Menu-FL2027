-- Only the team picker and pre-match lineups need the D3D11 badge pass.
-- No key processing, executable patching, network access or saved frame images.
local m = {}
local lib, surface, window, device, context
local stop, attempts, frames, live = false,0,0,false
local enabled, match_locked, reset, remaining = false,false,false,0
local screens = {
    ["exhibition/exhibiteamsel.json"]=true,
    ["exhibition/exhibimatchmenu.json"]=true,
    ["common/cmnmodematchmenu.json"]=true,
    ["match/matchtrainingteamsel.json"]=true,
    ["match/matchtrainingmatchmenu.json"]=true,
    ["matchmenusub/matchmenusubreturn.json"]=true,
}
local assets = {
    ["common/menu/parts/cmnteamselect.bin"]=true,
    ["common/menu/general/teamselectmatch.bin"]=true,
    ["common/menu/general/matchmenu.bin"]=true,
}
local function disable()
    if enabled then log("Badge lighting idle") end
    enabled,live=false,false
end
local function kickoff()
    match_locked=true
    disable()
end
local function enter()
    if not enabled then
        -- Discard a pending probe only when back on the render thread in a menu.
        enabled,reset=true,true
        remaining=360
        log("Badge lighting armed for menu")
    end
end
local function resource(ctx,filename)
    if stop or type(filename)~="string" then return end
    -- While playing, skip asset paths entirely. Only a flow can re-open a menu.
    if match_locked and filename:sub(-5)~=".json" and filename:sub(-5)~=".JSON" then return end
    local ext=filename:sub(-4):lower()
    if ext=="json" then
        local flow=filename:lower():gsub("\\","/"):match("^common/script/flow/(.+)$")
        if not flow then return end
        if screens[flow] then
            match_locked=false
            enter()
        elseif flow:sub(1,6)=="match/" or flow=="matchmenusub/matchmenuend.json"
            or flow=="common/cmnupdateprematch.json" or flow=="exhibition/exhibimatchinit.json" then
            kickoff()
        else
            if flow:sub(1,8)=="topmenu/" or flow=="ml/mlmainmanu.json" or flow=="bl/blmainmenu.json" then
                match_locked=false
            end
            disable()
        end
    elseif not match_locked and ext==".bin" and assets[filename:lower():gsub("\\","/")] then
        -- Some menu variants load their artwork without reloading the flow.
        enter()
    end
end
local function find_surface(ctx)
    local file = io.open(ctx.sider_dir .. "sider.log","rb")
    if not file then return end
    local report = file:read(1024*1024) or ""
    file:close()
    if not report:find("Filename match: \\FL_2026.exe",1,true) then return end
    local ptr, dev, dc, chain, hwnd = report:match(
      "IDXGISwapChain: (%x+)%s+==> device: (%x+)%s+==> device: %x+%s+==> device context: (%x+)%s+==> swap chain: (%x+)%s+==> window handle: (%x+)")
    if not ptr or chain~=ptr then return end
    local function as_pointer(s)
        local value = tonumber(s,16)
        if not value or value<65536 or value>=2^47 then return nil end
        return ffi.cast("void*",value)
    end
    window,device,context = as_pointer(hwnd),as_pointer(dev),as_pointer(dc)
    if not window or not device or not context then return end
    surface = as_pointer(ptr)
    if not surface then return end
    log("Matchday graphics session found")
end
local function update(ctx)
    if not surface then
        if frames%60~=0 then frames=frames+1 return end
        frames=frames+1
        attempts=attempts+1
        find_surface(ctx)
        if not surface then
            if attempts>=90 then stop=true log("No matching FL26 frame information. Effect off.") end
            return
        end
    end
    if reset then lib.TLReset(); reset=false end
    local state=lib.TLRender(surface,window,device,context)
    if state<0 then
        stop=true
        log("Matchday graphics disabled after device check "..state)
        return
    end
    if state==1 then
        if not live then live=true log("Matchday selector detected. Panel colours active.") end
        remaining=120
    else
        -- Bound probing if a mod suppresses the normal menu exit event.
        remaining=remaining-1
        if remaining<=0 then disable() end
    end
end
function m.display_frame(ctx)
    if not enabled or stop then return end
    update(ctx)
end
function m.init(ctx)
    if not ffi then log("Matchday requires Sider LuaJIT extensions. Effect off.") return end
    local path=ctx.sider_dir .. "modules\\TouchlineLight.dll"
    local check=io.open(path,"rb")
    if not check then log("TouchlineLight.dll missing. Effect off.") return end
    check:close()
    ffi.cdef[[
        int TLRender(void*,void*,void*,void*);
        void TLReset(void);
    ]]
    lib=ffi.load(path)
    ctx.register("livecpk_data_ready",resource)
    ctx.register("after_set_conditions",kickoff)
    ctx.register("context_reset",disable)
    ctx.register("display_frame",m.display_frame)
    log("Touchline menu-only panel colours ready")
end
return m
