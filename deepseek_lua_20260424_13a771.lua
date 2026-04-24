local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:wait()
local humanoid = char:WaitForChild("Humanoid")
local uis = game:GetService("UserInputService")
local rs = game:GetService("RunService")
local ts = game:GetService("TweenService")
local ws = workspace
local cg = game:GetService("CoreGui")
local rep = game:GetService("ReplicatedStorage")
local cam = ws.CurrentCamera
local lighting = game:GetService("Lighting")
local players = game:GetService("Players")

-- المتغيرات العامة (الأصلية)
local speed55 = false
local speedSteal = false
local spinbot = false
local autograb = false
local xrayon = false
local antirag = false
local floaton = false
local infjump = false

-- متغيرات DUEL OP الجديدة
local hubEnabled = false
local hubMain = nil
local hubToggleBtn = nil

-- إعدادات DUEL OP
local cfg = {
    NormalSpeed       = 60,
    CarrySpeed        = 30,
    FloatHeight       = 8,
    DodgeHeight       = 7,
    StealRadius       = 7,
    BatRadius         = 20,
    HardHitRadius     = 10,
    SpinSpeed         = 19,
    GravityPercent    = 70,
    HopPower          = 35,
    JumpPower         = 50,
    SpeedKey          = Enum.KeyCode.Q,
    AutoPlayLeft      = false,
    AutoPlayRight     = false,
    AutoSteal         = true,
    AutoBat           = true,
    BatAimbot         = false,
    AntiRagdoll       = true,
    InfiniteJump      = false,
    Float             = false,
    Dodge             = false,
    SpinBot           = false,
    Unwalk            = true,
    Optimizer         = false,
    PlayerESP         = true,
    LockUI            = false,
    MobileMode        = false,
    HardHit           = true,
    LowGravity        = false,
    FloatPlayL        = false,
    FloatPlayR        = false,
    AutoLeft          = false,
    AutoRight         = false,
    AutoTpLeft        = false,
    AutoTpRight       = false,
}

-- إحداثيات DUEL OP
local L1     = Vector3.new(-476.48, -6.28,  92.73)
local LEND   = Vector3.new(-483.12, -4.95,  94.80)
local LFINAL = Vector3.new(-473.38, -8.40,  22.34)
local R1     = Vector3.new(-476.16, -6.52,  25.62)
local REND   = Vector3.new(-483.04, -5.09,  23.14)
local RFINAL = Vector3.new(-476.17, -7.91,  97.91)
local FSPD, RSPD = 59, 30
local TP_A  = Vector3.new(-472.60, -7.00,  57.52)
local TP_B1 = Vector3.new(-472.65, -7.00,  95.69)
local TP_B2 = Vector3.new(-471.76, -7.00,  26.22)
local TP_F1 = Vector3.new(-483.59, -5.04, 104.24)
local TP_F2 = Vector3.new(-483.51, -5.10,  18.89)

-- ألوان DUEL OP
local T = {
    BG           = Color3.fromRGB(5, 5, 5),
    Surface      = Color3.fromRGB(10, 10, 10),
    Card         = Color3.fromRGB(20, 20, 20),
    CardHover    = Color3.fromRGB(35, 0, 0),
    Input        = Color3.fromRGB(15, 15, 15),
    Separator    = Color3.fromRGB(40, 0, 0),
    Border       = Color3.fromRGB(120, 0, 0),
    BorderHi     = Color3.fromRGB(255, 0, 0),
    Accent       = Color3.fromRGB(200, 0, 0),
    AccentMid    = Color3.fromRGB(220, 0, 0),
    AccentSoft   = Color3.fromRGB(255, 60, 60),
    AccentBright = Color3.fromRGB(255, 120, 120),
    Text         = Color3.fromRGB(255, 255, 255),
    TextSub      = Color3.fromRGB(200, 200, 200),
    TextMuted    = Color3.fromRGB(150, 150, 150),
    TrkOff       = Color3.fromRGB(30, 0, 0),
    TrkOn        = Color3.fromRGB(255, 0, 0),
    KnobOff      = Color3.fromRGB(120, 120, 120),
    KnobOn       = Color3.fromRGB(255, 0, 0),
    PrgBG        = Color3.fromRGB(20, 0, 0),
    PrgFill      = Color3.fromRGB(255, 0, 0),
    ErrRed       = Color3.fromRGB(255, 0, 0),
    Green        = Color3.fromRGB(0, 255, 100)
}

-- ============ دوال مساعدة DUEL OP ============
local vHum, vRoot
local function bindChar(char)
    vHum = char:WaitForChild("Humanoid")
    vRoot = char:WaitForChild("HumanoidRootPart")
end
if player.Character then bindChar(player.Character) end
player.CharacterAdded:Connect(bindChar)

local function getHRP() local c = player.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = player.Character; return c and c:FindFirstChildOfClass("Humanoid") end

-- Speed Toggle
local speedToggled = false
uis.InputBegan:Connect(function(inp, gameProcessed)
    if gameProcessed or not hubEnabled then return end
    if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == cfg.SpeedKey then
        speedToggled = not speedToggled
    end
end)

-- Speed Handler
rs.Heartbeat:Connect(function()
    if not hubEnabled or not vHum or not vRoot then return end
    local spd = speedToggled and cfg.NormalSpeed or cfg.CarrySpeed
    local md = vHum.MoveDirection
    if md.Magnitude > 0 then
        vRoot.AssemblyLinearVelocity = Vector3.new(md.X*spd, vRoot.AssemblyLinearVelocity.Y, md.Z*spd)
    end
end)

-- Infinite Jump (DUEL OP)
uis.JumpRequest:Connect(function()
    if not hubEnabled or not cfg.InfiniteJump then return end
    local hrp = getHRP(); if not hrp then return end
    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 50, hrp.AssemblyLinearVelocity.Z)
end)

-- SpinBot DUEL OP
local spinBAV = nil
local function killSpin()
    if spinBAV then spinBAV:Destroy(); spinBAV = nil end
    local c = player.Character
    if c then
        local r = c:FindFirstChild("HumanoidRootPart")
        if r then
            for _,v in pairs(r:GetChildren()) do
                if v.Name == "EgoSpinBAV" then v:Destroy() end
            end
        end
    end
end
local function startSpinDUEL()
    killSpin()
    local c = player.Character; if not c then return end
    local root = c:FindFirstChild("HumanoidRootPart"); if not root then return end
    spinBAV = Instance.new("BodyAngularVelocity")
    spinBAV.Name = "EgoSpinBAV"
    spinBAV.MaxTorque = Vector3.new(0, math.huge, 0)
    spinBAV.AngularVelocity = Vector3.new(0, cfg.SpinSpeed, 0)
    spinBAV.Parent = root
end
rs.Heartbeat:Connect(function()
    if not hubEnabled then return end
    if cfg.SpinBot and spinBAV and player.Character then
        spinBAV.AngularVelocity = Vector3.new(0, cfg.SpinSpeed, 0)
    end
end)

-- Anti Ragdoll DUEL OP
local ragConns = {}
local lastVel = Vector3.new()
local function ragClean()
    local char = player.Character; if not char then return end
    for _,v in pairs(char:GetDescendants()) do
        if v:IsA("BallSocketConstraint") or v:IsA("HingeConstraint") or v:IsA("NoCollisionConstraint") then
            pcall(function() v:Destroy() end)
        elseif v:IsA("Motor6D") then v.Enabled = true end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local anim = hum:FindFirstChildOfClass("Animator")
        if anim then
            for _,t in pairs(anim:GetPlayingAnimationTracks()) do
                local n = t.Animation and t.Animation.Name:lower() or ""
                if n:find("rag") or n:find("fall") or n:find("hurt") then t:Stop(0) end
            end
        end
    end
end
local function enableAntiRagdollDUEL()
    local char = player.Character or player.CharacterAdded:Wait()
    local hum = char:WaitForChild("Humanoid")
    table.insert(ragConns, hum.StateChanged:Connect(function()
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
        ragClean()
    end))
    table.insert(ragConns, rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.AntiRagdoll then return end
        local c = player.Character; if not c then return end
        local hrp = c:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        local vel = hrp.AssemblyLinearVelocity
        if (vel - lastVel).Magnitude > 40 and vel.Magnitude > 25 then
            hrp.AssemblyLinearVelocity = vel.Unit * 15
        end
        lastVel = vel; ragClean()
    end))
end
local function disableAntiRagdollDUEL()
    for _,c in pairs(ragConns) do pcall(function() c:Disconnect() end) end
    ragConns = {}
end

-- Auto Bat DUEL OP
local batCD = false
local batRing = nil
local function getBat()
    local char = player.Character; if not char then return nil end
    for _,t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") and t.Name:lower():find("bat") then return t end
    end
    local bp = player:FindFirstChild("Backpack")
    if bp then
        for _,t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower():find("bat") then
                t.Parent = char; return t end
        end
    end
end
local function hitBat()
    if batCD then return end; batCD = true
    local bat = getBat()
    if bat then
        pcall(function()
            bat:Activate()
            local evt = bat:FindFirstChildWhichIsA("RemoteEvent")
            if evt then evt:FireServer() end
        end)
    end
    task.delay(0.08, function() batCD = false end)
end
local function closestPlayerDUEL()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil, math.huge end
    local best, bestD = nil, math.huge
    for _,p in ipairs(players:GetPlayers()) do
        if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (hrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < bestD then bestD = d; best = p end
        end
    end
    return best, bestD
end
local function flyToFront(tHRP)
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local front = tHRP.Position + tHRP.CFrame.LookVector * 1.5
    local dir = Vector3.new(front.X - hrp.Position.X, 0, front.Z - hrp.Position.Z)
    if dir.Magnitude < 0.1 then return end
    hrp.AssemblyLinearVelocity = Vector3.new(dir.Unit.X*56.5, hrp.AssemblyLinearVelocity.Y, dir.Unit.Z*56.5)
end
local function showBatRing()
    if batRing and batRing.Parent then return end
    local char = player.Character; if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local r = Instance.new("Part")
    r.Name = "22sBatRing"
    r.Size = Vector3.new(cfg.BatRadius*2, 0.2, cfg.BatRadius*2)
    r.Anchored = true; r.CanCollide = false
    r.Material = Enum.Material.Neon
    r.Color = T.AccentMid; r.Transparency = 0.35
    r.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y-2.5, hrp.Position.Z)
    r.Parent = ws
    Instance.new("CylinderMesh", r)
    batRing = r
end
local function hideBatRing()
    if batRing then batRing:Destroy(); batRing = nil end
end
if not _G.TwoBatLoop then
    _G.TwoBatLoop = true
    rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.AutoBat then return end
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if batRing and batRing.Parent and hrp then
            batRing.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y-2.5, hrp.Position.Z)
            batRing.Size = Vector3.new(cfg.BatRadius*2, 0.2, cfg.BatRadius*2)
        end
        if not hrp then return end
        local target, dist = closestPlayerDUEL()
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            flyToFront(target.Character.HumanoidRootPart)
            if dist <= 5 then hitBat() end
        end
    end)
end

-- Player ESP DUEL OP
local espConns = {}
local function makeESP(plr)
    if plr == player or not plr.Character then return end
    local char = plr.Character
    pcall(function() char["undeacted"]:Destroy() end)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not (hrp and head) then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Name = "undeacted"; box.Adornee = hrp
    box.Size = Vector3.new(4,6,2); box.Color3 = T.AccentMid
    box.Transparency = 0.5; box.ZIndex = 10
    box.AlwaysOnTop = true; box.Parent = char
    local bb = Instance.new("BillboardGui")
    bb.Name = "UndeactedName"; bb.Adornee = head
    bb.Size = UDim2.new(0,200,0,50)
    bb.StudsOffset = Vector3.new(0,3,0)
    bb.AlwaysOnTop = true; bb.Parent = char
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1,0,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Text = plr.DisplayName or plr.Name
    lbl.TextColor3 = T.AccentBright
    lbl.Font = Enum.Font.GothamBold
    lbl.TextScaled = true
    lbl.TextStrokeTransparency = 0.5
    lbl.Parent = bb
end
local function removeESP(plr)
    if not plr.Character then return end
    pcall(function() plr.Character["undeacted"]:Destroy() end)
end
local function enableESP()
    for _,plr in ipairs(players:GetPlayers()) do
        if plr ~= player then
            if plr.Character then makeESP(plr) end
            table.insert(espConns, plr.CharacterAdded:Connect(function()
                task.wait(0.1)
                if hubEnabled and cfg.PlayerESP then makeESP(plr) end
            end))
        end
    end
    table.insert(espConns, players.PlayerAdded:Connect(function(plr)
        if plr == player then return end
        table.insert(espConns, plr.CharacterAdded:Connect(function()
            task.wait(0.1)
            if hubEnabled and cfg.PlayerESP then makeESP(plr) end
        end))
    end))
end
local function disableESP()
    for _,plr in ipairs(players:GetPlayers()) do removeESP(plr) end
    for _,c in ipairs(espConns) do
        if c and c.Connected then c:Disconnect() end
    end
    espConns = {}
end

-- Optimizer + XRay DUEL OP
local xrayOrig = {}
local function enableOptimizer()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        lighting.GlobalShadows = false
        lighting.FogEnd = 9e9; lighting.FogStart = 9e9
        for _,fx in ipairs(lighting:GetChildren()) do
            if fx:IsA("PostEffect") then fx.Enabled = false end
        end
    end)
    pcall(function()
        for _,obj in ipairs(ws:GetDescendants()) do
            pcall(function()
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                    obj.Enabled = false; obj:Destroy()
                elseif obj:IsA("SelectionBox") then obj:Destroy()
                elseif obj:IsA("BasePart") then
                    obj.CastShadow = false
                    for _,child in ipairs(obj:GetChildren()) do
                        if child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") then
                            child:Destroy() end
                    end
                elseif obj:IsA("Sky") then obj:Destroy() end
            end)
        end
    end)
end
local function disableOptimizer()
    pcall(function()
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
        lighting.GlobalShadows = true
        lighting.FogEnd = 100000; lighting.FogStart = 0
    end)
end
local function enableXrayDUEL()
    xrayOrig = {}
    pcall(function()
        for _,obj in ipairs(ws:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Anchored and (obj.Name:lower():find("base") or (obj.Parent and obj.Parent.Name:lower():find("base"))) then
                xrayOrig[obj] = obj.LocalTransparencyModifier
                obj.LocalTransparencyModifier = 0.88
            end
        end
    end)
end
local function disableXrayDUEL()
    for part, val in pairs(xrayOrig) do
        if part and part.Parent then
            part.LocalTransparencyModifier = val
        end
    end
    xrayOrig = {}
end

-- Float & Dodge DUEL OP
local floatConn = nil
local function startFloatDUEL()
    if floatConn then floatConn:Disconnect() end
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + cfg.FloatHeight, hrp.Position.Z)
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
        end
    end
    floatConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.Float then floatConn:Disconnect(); floatConn = nil; return end
        local c = player.Character; if not c then return end
        local h = c:FindFirstChild("HumanoidRootPart"); if not h then return end
        h.AssemblyLinearVelocity = Vector3.new(h.AssemblyLinearVelocity.X, 0, h.AssemblyLinearVelocity.Z)
    end)
end
local function stopFloatDUEL()
    cfg.Float = false
    if floatConn then floatConn:Disconnect(); floatConn = nil end
end

local dodgeConn = nil
local function startDodge()
    if dodgeConn then dodgeConn:Disconnect() end
    local char = player.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y + cfg.DodgeHeight, hrp.Position.Z)
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
        end
    end
    dodgeConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.Dodge then dodgeConn:Disconnect(); dodgeConn = nil; return end
        local c = player.Character; if not c then return end
        local h = c:FindFirstChild("HumanoidRootPart"); if not h then return end
        h.AssemblyLinearVelocity = Vector3.new(h.AssemblyLinearVelocity.X, 0, h.AssemblyLinearVelocity.Z)
    end)
end
local function stopDodge()
    cfg.Dodge = false
    if dodgeConn then dodgeConn:Disconnect(); dodgeConn = nil end
end

-- Hard Hit Ring DUEL OP
local hhRing = nil
local function showHHRing()
    local char = player.Character; if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    if hhRing and hhRing.Parent then return end
    local cyl = Instance.new("CylinderHandleAdornment")
    cyl.Name = "undeactedHHRing"; cyl.Adornee = hrp
    cyl.Color3 = T.AccentSoft; cyl.AlwaysOnTop = true; cyl.Transparency = 0
    cyl.Radius = cfg.HardHitRadius
    cyl.InnerRadius = cfg.HardHitRadius - 0.3
    cyl.Height = 0.15
    cyl.CFrame = CFrame.new(0, -3, 0)
    cyl.Parent = hrp; hhRing = cyl
end
local function hideHHRing()
    if hhRing then hhRing:Destroy(); hhRing = nil end
end
rs.Heartbeat:Connect(function()
    if not hubEnabled or not cfg.HardHit then return end
    local char = player.Character; if not char then return end
    if not char:FindFirstChild("HumanoidRootPart") then return end
    if not hhRing or not hhRing.Parent then showHHRing() end
    if hhRing then
        hhRing.Radius = cfg.HardHitRadius
        hhRing.InnerRadius = cfg.HardHitRadius - 0.3
    end
end)

-- Unwalk DUEL OP
local unwalkConn = nil
local function enableUnwalk()
    local char = player.Character; if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid"); if not hum then return end
    local anim = hum:FindFirstChildOfClass("Animator"); if not anim then return end
    for _,t in ipairs(anim:GetPlayingAnimationTracks()) do t:Stop(0) end
    if unwalkConn then unwalkConn:Disconnect() end
    unwalkConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.Unwalk then
            unwalkConn:Disconnect(); unwalkConn = nil; return end
        local c = player.Character; if not c then return end
        local h = c:FindFirstChildOfClass("Humanoid"); if not h then return end
        local an = h:FindFirstChildOfClass("Animator"); if not an then return end
        for _,t in ipairs(an:GetPlayingAnimationTracks()) do t:Stop(0) end
    end)
end
local function disableUnwalk()
    if unwalkConn then unwalkConn:Disconnect(); unwalkConn = nil end
end

-- Low Gravity DUEL OP
local normalGrav = ws.Gravity
local lowGravConn = nil
local function applyLowGrav()
    if not hubEnabled or not cfg.LowGravity then
        ws.Gravity = normalGrav
        if lowGravConn then lowGravConn:Disconnect(); lowGravConn = nil end
        return
    end
    ws.Gravity = normalGrav * (cfg.GravityPercent / 100)
    if lowGravConn then lowGravConn:Disconnect() end
    lowGravConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not cfg.LowGravity then
            ws.Gravity = normalGrav
            lowGravConn:Disconnect(); lowGravConn = nil; return
        end
        ws.Gravity = normalGrav * (cfg.GravityPercent / 100)
        local char = player.Character; if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart"); if not hrp then return end
        if hrp.AssemblyLinearVelocity.Y < -cfg.HopPower then
            hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, -cfg.HopPower, hrp.AssemblyLinearVelocity.Z)
        end
    end)
end

-- Teleport DUEL OP
local isTeleporting = false
local hasRecovered = true
local function moveTo(pos)
    local char = player.Character; if not char then return end
    char:PivotTo(CFrame.new(pos))
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp then hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0) end
end
local function executeTpSequence(side)
    isTeleporting = true
    hasRecovered = false
    local targetB = side == "Left" and TP_B1 or TP_B2
    local targetFinal = side == "Left" and TP_F1 or TP_F2
    moveTo(TP_A); task.wait(0.12)
    moveTo(targetB); task.wait(0.12)
    moveTo(targetFinal)
    isTeleporting = false
end
rs.Heartbeat:Connect(function()
    if not hubEnabled then return end
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local state = hum:GetState()
    local isRag = (state == Enum.HumanoidStateType.Physics or state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown)
    if not isRag then hasRecovered = true end
    if not isTeleporting and hasRecovered and isRag then
        if cfg.AutoTpLeft then
            task.spawn(function() executeTpSequence("Left") end)
        elseif cfg.AutoTpRight then
            task.spawn(function() executeTpSequence("Right") end)
        end
    end
end)

-- Auto Left/Right DUEL OP
local alEnabled, arEnabled = false, false
local alPhase, arPhase = 1, 1
local alConn, arConn = nil, nil
local function stopAutoLeft()
    if alConn then alConn:Disconnect(); alConn = nil end
    alPhase = 1; alEnabled = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end
local function stopAutoRight()
    if arConn then arConn:Disconnect(); arConn = nil end
    arPhase = 1; arEnabled = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end
local function startAutoLeft()
    if alConn then alConn:Disconnect() end; alPhase = 1
    alConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not alEnabled then return end
        local h, hum = getHRP(), getHum(); if not h or not hum then return end
        local target = alPhase == 1 and L1 or LEND
        local d = Vector3.new(target.X - h.Position.X, 0, target.Z - h.Position.Z)
        if d.Magnitude < 1 then
            if alPhase == 1 then alPhase = 2; return
            else
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0,0,0)
                stopAutoLeft(); return
            end
        end
        local md = d.Unit; hum:Move(md, false)
        h.AssemblyLinearVelocity = Vector3.new(md.X*FSPD, h.AssemblyLinearVelocity.Y, md.Z*FSPD)
    end)
end
local function startAutoRight()
    if arConn then arConn:Disconnect() end; arPhase = 1
    arConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not arEnabled then return end
        local h, hum = getHRP(), getHum(); if not h or not hum then return end
        local target = arPhase == 1 and R1 or REND
        local d = Vector3.new(target.X - h.Position.X, 0, target.Z - h.Position.Z)
        if d.Magnitude < 1 then
            if arPhase == 1 then arPhase = 2; return
            else
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0,0,0)
                stopAutoRight(); return
            end
        end
        local md = d.Unit; hum:Move(md, false)
        h.AssemblyLinearVelocity = Vector3.new(md.X*FSPD, h.AssemblyLinearVelocity.Y, md.Z*FSPD)
    end)
end

-- Auto Play DUEL OP
local aplConn, aprConn = nil, nil
local aplOn, aprOn = false, false
local aplPhase, aprPhase = 1, 1
local function stopAutoPlayLeft()
    if aplConn then aplConn:Disconnect(); aplConn = nil end
    aplPhase = 1; aplOn = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end
local function stopAutoPlayRight()
    if aprConn then aprConn:Disconnect(); aprConn = nil end
    aprPhase = 1; aprOn = false
    local h = getHum(); if h then h:Move(Vector3.zero, false) end
end
local function startAutoPlayLeft()
    if aplConn then aplConn:Disconnect() end; aplPhase = 1
    aplConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not aplOn then return end
        local h, hum = getHRP(), getHum(); if not h or not hum then return end
        if aplPhase == 1 then
            local d = Vector3.new(L1.X-h.Position.X, 0, L1.Z-h.Position.Z)
            if d.Magnitude < 1 then aplPhase = 2; return end
            local md = d.Unit; hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X*FSPD, h.AssemblyLinearVelocity.Y, md.Z*FSPD)
        elseif aplPhase == 2 then
            local d = Vector3.new(LEND.X-h.Position.X, 0, LEND.Z-h.Position.Z)
            if d.Magnitude < 1 then
                aplPhase = 0; hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0,0,0)
                task.delay(0.1, function() if aplOn then aplPhase = 3 end end)
                return
            end
            local md = d.Unit; hum:Move(md, false)
            h.AssemblyLinearVelocity = Vector3.new(md.X*FSPD, h.AssemblyLinearVelocity.Y, md.Z*FSPD)
        elseif aplPhase == 0 then return
        elseif aplPhase == 3 then
            local d = Vector3.new(L1.X-h.Position.X, 0, L1.Z-h.Position.Z)
            if d.Magnitude < 1 then aplPhase = 4; return end
            local md = d.Unit; hum:Move(md, false)
            local vy = cfg.FloatPlayL and math.clamp((11-h.Position.Y)*5, -RSPD, RSPD) or h.AssemblyLinearVelocity.Y
            h.AssemblyLinearVelocity = Vector3.new(md.X*RSPD, vy, md.Z*RSPD)
        elseif aplPhase == 4 then
            local d = Vector3.new(LFINAL.X-h.Position.X, 0, LFINAL.Z-h.Position.Z)
            if d.Magnitude < 1 then
                hum:Move(Vector3.zero, false)
                h.AssemblyLinearVelocity = Vector3.new(0,0,0)
                stopAutoPlayLeft(); return
            end
            local md = d.Unit; hum:Move(md, false)
            local vy = cfg.FloatPlayL and math.clamp((11-h.Position.Y)*5, -RSPD, RSPD) or h.AssemblyLinearVelocity.Y
            h.AssemblyLinearVelocity = Vector3.new(md.X*RSPD, vy, md.Z*RSPD)
        end
    end)
end
local function startAutoPlayRight()
    if aprConn then aprConn:Disconnect() end; aprPhase = 1
    aprConn = rs.Heartbeat:Connect(function()
        if not hubEnabled or not aprOn then return end
        local h, hum = getHRP(), getHum(); if not h or not hum then return end
        if aprPhase == 1 then
            local d = Vector3.new(R1.X-h.Position.X, 0, R1.Z-h.Position.Z)
            if d.Magnitude < 1 then aprPhase = 2; return end
            local md = d.Unit; hum:Move(md, false)