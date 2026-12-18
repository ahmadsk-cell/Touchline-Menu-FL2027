-- Local FL26 preview. Only invoked by Sider on the game's frame thread.
-- No key processing, executable patching, network access or saved frame images.
local m = {}
local lib, surface, window, device, context
local stop, attempts, frames, live = false,0,0,false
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
    local state=lib.TLRender(surface,window,device,context)
    if state<0 then
        stop=true
        log("Matchday graphics disabled after device check "..state)
        return
    end
    if state==1 and not live then live=true log("Matchday selector detected. Panel colours active.") end
end
function m.display_frame(ctx)
    if stop then return end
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
    lib.TLReset()
    ctx.register("display_frame",m.display_frame)
    log("Touchline panel colours ready")
end
return m
