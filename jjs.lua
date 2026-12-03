-- language: Luau | executor: Delta (mobile) | game: Jujutsu Shenanigans
-- lock-on suave + auto block com timing humano | client-side only

local b=function(s)local r=""for i=1,#s do r=r..string.char(string.byte(s,i)~0x5A)end return r end
local S={b("\x19\x27\x3B\x27\x33\x37"),b("\x1D\x2F\x3D"),b("\x17\x26\x38\x33\x2B\x37\x2B\x33\x38"),b("\x08\x3F\x3B\x25\x37\x37\x1E\x3B\x3D\x37\x38\x2B\x38"),b("\x11\x3F\x3B\x25\x37")}

local _P=game:GetService(S[1])
local _R=game:GetService(S[2].."Service")
local _U=game:GetService(S[4])
local _lp=_P.LocalPlayer
local _cam=workspace.CurrentCamera
local _vim=game:GetService("VirtualInputManager")

local _c={
    [1]=true,   -- lock-on enabled
    [2]=120,    -- FOV (pixels)
    [3]=Enum.KeyCode.Q,   -- lock-on toggle
    [4]=0.16,   -- smoothness
    [5]="Head", -- aim part
    [6]=true,   -- auto block enabled
    [7]=0.17,   -- block reaction min (segundos)
    [8]=0.29,   -- block reaction max
    [9]=Enum.KeyCode.F    -- block key
}

local _lk=nil
local _bl=false

local function _gc(p) return p and p.Character end
local function _gr(c) return c and c:FindFirstChild("HumanoidRootPart") end
local function _ia(p)
    local c=_gc(p) if not c then return false end
    local h=c:FindFirstChildOfClass("Humanoid")
    return h and h.Health>0
end

local function _ws(pos)
    local sp,on=_cam:WorldToScreenPoint(pos)
    if not on then return nil end
    return Vector2.new(sp.X,sp.Y)
end

local function _sc()
    return Vector2.new(_cam.ViewportSize.X/2,_cam.ViewportSize.Y/2)
end

local function _sd(pos)
    local sp=_ws(pos) if not sp then return 1e9 end
    return(sp-_sc()).Magnitude
end

local function _ce()
    local bst,bd=nil,1e9
    for _,p in ipairs(_P:GetPlayers()) do
        if p==_lp then continue end
        if not _ia(p) then continue end
        local c=_gc(p) if not c then continue end
        local pt=c:FindFirstChild(_c[5]) or _gr(c)
        if not pt then continue end
        local d=_sd(pt.Position)
        if d<_c[2] and d<bd then bst=p bd=d end
    end
    return bst
end

-- toggle lock-on
_U.InputBegan:Connect(function(inp,gpe)
    if gpe then return end
    if inp.KeyCode==_c[3] then
        _lk=_lk and nil or _ce()
    end
end)

-- suaviza câmera pro alvo
_R.RenderStepped:Connect(function()
    if not _c[1] then return end
    if not _lk then return end
    if not _ia(_lk) then _lk=nil return end
    local c=_gc(_lk) if not c then _lk=nil return end
    local pt=c:FindFirstChild(_c[5]) or _gr(c)
    if not pt then return end
    local tsp=_ws(pt.Position) if not tsp then return end
    local ctr=_sc()
    local dx=(tsp.X-ctr.X)*_c[4]
    local dy=(tsp.Y-ctr.Y)*_c[4]
    _vim:SendMouseMoveEvent(dx,dy,workspace)
end)

local function _hd()
    return _c[7]+math.random()*(_c[8]-_c[7])
end

local _atk={
    [0x01]="attack",[0x02]="punch",[0x03]="strike",
    [0x04]="swing",[0x05]="combo",[0x06]="hit",
    [0x07]="slash",[0x08]="kick"
}

_R.Heartbeat:Connect(function()
    if not _c[6] then return end
    local mc=_gc(_lp) if not mc then return end
    local mr=_gr(mc) if not mr then return end
    for _,p in ipairs(_P:GetPlayers()) do
        if p==_lp then continue end
        local c=_gc(p) if not c then continue end
        local r=_gr(c) if not r then continue end
        if(mr.Position-r.Position).Magnitude>20 then continue end
        local h=c:FindFirstChildOfClass("Humanoid")
        if not h then continue end
        local an=h:FindFirstChildOfClass("Animator")
        if not an then continue end
        for _,tr in ipairs(an:GetPlayingAnimationTracks()) do
            local nm=tr.Name:lower()
            local hit=false
            for _,v in pairs(_atk) do
                if nm:find(v) then hit=true break end
            end
            if hit and not _bl then
                task.delay(_hd(),function()
                    _bl=true
                    _vim:SendKeyEvent(true,_c[9],false,game)
                    task.wait(0.14+math.random()*0.09)
                    _vim:SendKeyEvent(false,_c[9],false,game)
                    task.wait(0.08)
                    _bl=false
                end)
                break
            end
        end
    end
end)

print("[silent] carregado | lock-on: Q | auto-block: F")
