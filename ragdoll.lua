-- МЕНЮ ДЛЯ RAGDOLL ENGINE (Xeno) v14
-- Поиск | Телепорт по курсору | Телепорт по игроку под прицелом | Follow
-- Anti-Kick | FOV | Player ESP | Тосты | Свайп вкладок | Пульсация | Статус-бар | 2 темы
print("[МЕНЮ] Скрипт запустился")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local player = Players.LocalPlayer

-- ===== ТЕМА: "DARK" или "LIGHT" =====
local THEME_NAME = "DARK"

local THEMES = {
    DARK = {
        Bg       = Color3.fromRGB(12, 12, 15),
        BgTop    = Color3.fromRGB(20, 20, 25),
        BgBottom = Color3.fromRGB(9, 9, 11),
        Sidebar  = Color3.fromRGB(15, 15, 19),
        Element  = Color3.fromRGB(24, 24, 30),
        Element2 = Color3.fromRGB(34, 34, 42),
        Hover    = Color3.fromRGB(42, 42, 51),
        Line     = Color3.fromRGB(46, 46, 55),
        Accent   = Color3.fromRGB(235, 235, 240),
        Muted    = Color3.fromRGB(120, 120, 132),
        Text     = Color3.fromRGB(224, 224, 232),
        TextDim  = Color3.fromRGB(145, 145, 158),
        Danger   = Color3.fromRGB(200, 65, 60),
        PillOn   = Color3.fromRGB(235, 235, 240),
        KnobOn   = Color3.fromRGB(15, 15, 20),
        ToastBg  = Color3.fromRGB(20, 20, 26),
    },
    LIGHT = {
        Bg       = Color3.fromRGB(244, 244, 248),
        BgTop    = Color3.fromRGB(252, 252, 255),
        BgBottom = Color3.fromRGB(230, 230, 238),
        Sidebar  = Color3.fromRGB(236, 236, 242),
        Element  = Color3.fromRGB(250, 250, 254),
        Element2 = Color3.fromRGB(225, 225, 234),
        Hover    = Color3.fromRGB(216, 216, 228),
        Line     = Color3.fromRGB(198, 198, 210),
        Accent   = Color3.fromRGB(35, 35, 48),
        Muted    = Color3.fromRGB(150, 150, 165),
        Text     = Color3.fromRGB(30, 30, 40),
        TextDim  = Color3.fromRGB(110, 110, 128),
        Danger   = Color3.fromRGB(215, 65, 55),
        PillOn   = Color3.fromRGB(45, 45, 58),
        KnobOn   = Color3.fromRGB(255, 255, 255),
        ToastBg  = Color3.fromRGB(255, 255, 255),
    },
}

-- ===== КОНТЕЙНЕР GUI =====
local guiParent = nil
if gethui then
    guiParent = gethui()
elseif pcall(function() return game:GetService("CoreGui") end) then
    guiParent = game:GetService("CoreGui")
elseif player and player:FindFirstChild("PlayerGui") then
    guiParent = player.PlayerGui
end
if not guiParent then
    warn("[МЕНЮ] Нет контейнера GUI — запусти ещё раз внутри игры")
    return
end

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    inst.Parent = parent
    return inst
end

local function clearOld()
    local oldMenu = guiParent:FindFirstChild("XenoMenu")
    if oldMenu then oldMenu:Destroy() end
end

-- ===== СОСТОЯНИЕ (живёт между пересозданиями UI) =====
local Running = true
local Config = {
    Fly = false,
    FlySpeed = 60,
    Speed = 16,
    JumpPower = 50,
    Noclip = false,
    AntiRagdoll = false,
    AntiTouch = false,
    Spin = false,
    SpinSpeed = 20,
    Chameleon = false,
    Rainbow = false,
    ESP = false,
    Follow = false,
    FOVOn = false,
    FOV = 90,
    AntiKick = false,
}
local ToggleSync = {}

-- ===== ХЕЛПЕРЫ ПЕРСОНАЖА =====
local function getHRP(plr)
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function resetCharacterPhysics(char)
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hrp then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
    if hum then
        hum.WalkSpeed = Config.Speed
        hum.UseJumpPower = true
        hum.JumpPower = Config.JumpPower
    end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
            part.Massless = false
            part.CustomPhysicalProperties = nil
        end
    end
end

local function clearForeignForces(hrp)
    if not hrp then return end
    for _, d in ipairs(hrp:GetChildren()) do
        if d:IsA("BodyVelocity")
        or d:IsA("BodyForce")
        or d:IsA("BodyPosition")
        or d:IsA("LinearVelocity")
        or d:IsA("AlignPosition")
        or d:IsA("VectorForce") then
            if not (Config.Fly and d:IsA("BodyVelocity") and d.MaxForce == Vector3.new(1e5, 1e5, 1e5)) then
                d:Destroy()
            end
        end
    end
end

-- ===== FLY =====
local flyBV, flyGyro
local function enableFly()
    local hrp = getHRP(player)
    if not hrp then return end
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent = hrp
    flyGyro = Instance.new("BodyGyro")
    flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    flyGyro.P = 1e4
    flyGyro.Parent = hrp
end

local function disableFly()
    if flyBV then flyBV:Destroy() end
    if flyGyro then flyGyro:Destroy() end
    flyBV, flyGyro = nil, nil
    resetCharacterPhysics(player.Character)
end

local function updateFly()
    if not Running or not Config.Fly then return end
    local hrp = getHRP(player)
    if not hrp or not flyBV then return end
    local dir = Vector3.zero
    local camCF = Camera.CFrame
    if UIS:IsKeyDown(Enum.KeyCode.W) then dir += camCF.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.S) then dir -= camCF.LookVector end
    if UIS:IsKeyDown(Enum.KeyCode.A) then dir -= camCF.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.D) then dir += camCF.RightVector end
    if UIS:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
    if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then dir -= Vector3.new(0, 1, 0) end
    flyBV.Velocity = dir * Config.FlySpeed
    flyGyro.CFrame = camCF
end

-- ===== SPEED / JUMP =====
local function applySpeed()
    if not Running then return end
    local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = Config.Speed
        hum.UseJumpPower = true
        hum.JumpPower = Config.JumpPower
    end
end

-- ===== NOCLIP =====
local function updateNoclip()
    if not Running or not Config.Noclip then return end
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

-- ===== ANTI-RAGDOLL v3 =====
local hookedHumans = {}
local jointTemplate = {}

local function saveTemplate(char)
    if not char or #jointTemplate > 0 then return end
    for _, j in ipairs(char:GetDescendants()) do
        if j:IsA("Motor6D") then
            table.insert(jointTemplate, {
                Name = j.Name,
                Parent = j.Parent,
                Part0 = j.Part0,
                Part1 = j.Part1,
                C0 = j.C0,
                C1 = j.C1,
            })
        end
    end
end

local function reJoints(char)
    if #jointTemplate == 0 then return end
    local existing = {}
    for _, j in ipairs(char:GetDescendants()) do
        if j:IsA("Motor6D") then
            existing[j.Name] = true
            if not j.Enabled then j.Enabled = true end
        elseif j:IsA("BallSocketConstraint")
        or j:IsA("HingeConstraint")
        or j:IsA("RagdollConstraint")
        or j:IsA("NoCollisionConstraint") then
            j:Destroy()
        end
    end
    for _, t in ipairs(jointTemplate) do
        if not existing[t.Name] and t.Parent and t.Parent.Parent == char then
            local m = Instance.new("Motor6D")
            m.Name = t.Name
            m.Part0 = t.Part0
            m.Part1 = t.Part1
            m.C0 = t.C0
            m.C1 = t.C1
            m.Enabled = true
            m.Parent = t.Parent
        end
    end
end

local function hookHumanoidChangeState(hum)
    if not hum or hookedHumans[hum] then return end
    hookedHumans[hum] = true
    if type(hookfunction) == "function" then
        local oldFn
        oldFn = hookfunction(hum.ChangeState, function(self, state)
            if Running and Config.AntiRagdoll then
                if state == Enum.HumanoidStateType.Physics
                or state == Enum.HumanoidStateType.FallingDown
                or state == Enum.HumanoidStateType.Ragdoll then
                    return
                end
            end
            return oldFn(self, state)
        end)
    end
end

local function forceRunning(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local st = hum:GetState()
    if st == Enum.HumanoidStateType.Physics
    or st == Enum.HumanoidStateType.FallingDown
    or st == Enum.HumanoidStateType.Ragdoll then
        hum.PlatformStand = false
        hum.AutoRotate = true
        reJoints(char)
        pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
    end
end

local function applyAntiRagdollOnce()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    saveTemplate(char)
    hookHumanoidChangeState(hum)
    pcall(function()
        hum:SetStateEnabled(Enum.HumanoidStateType.Physics, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
    end)
    reJoints(char)
    forceRunning(char)
end

local function updateAntiRagdoll()
    if not Running or not Config.AntiRagdoll then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    hookHumanoidChangeState(hum)
    reJoints(char)
    forceRunning(char)
    clearForeignForces(char:FindFirstChild("HumanoidRootPart"))
end

-- ===== ANTI-TOUCH v5: тебя невозможно сдвинуть =====
-- Чужие силы и сварки срываются, внешние импульсы гасятся ограничением скорости.
-- Твоё собственное управление (ходьба/прыжок/Fly) не ограничивается.
local antiTouchAcc = 0
local otherPartsCache = {}

local function updateAntiTouch(dt)
    if not Running or not Config.AntiTouch then return end
    antiTouchAcc += dt
    if antiTouchAcc < 0.1 then return end
    antiTouchAcc = 0

    local char = player.Character

    -- 1) проход сквозь чужих игроков
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local oc = other.Character
            if oc and oc.Parent then
                local parts = otherPartsCache[oc]
                if not parts then
                    local arr = {}
                    for _, p in ipairs(oc:GetDescendants()) do
                        if p:IsA("BasePart") then table.insert(arr, p) end
                    end
                    otherPartsCache[oc] = arr
                    parts = arr
                end
                for _, part in ipairs(parts) do
                    if part.Parent then part.CanCollide = false end
                end
            end
        end
    end
    for oc in pairs(otherPartsCache) do
        if not oc.Parent then otherPartsCache[oc] = nil end
    end

    if not char then return end

    -- 2) срыв сварок и липучек с нашего тела
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("TouchTransmitter") then
            part:Destroy()
        elseif part:IsA("BasePart") then
            for _, j in ipairs(part:GetJoints()) do
                if j:IsA("Weld") or j:IsA("WeldConstraint") then
                    local other = (j.Part0 == part) and j.Part1 or j.Part0
                    if other and not other:IsDescendantOf(char) then
                        j:Destroy()
                    end
                end
            end
        end
    end

    -- 3) гашение внешних импульсов: горизонтальную скорость держим в пределах ходьбы
    --    (толкнуть/отбросить не выйдет, свои команды работают как обычно)
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and not Config.Fly then
        local v = hrp.AssemblyLinearVelocity
        local horiz = Vector3.new(v.X, 0, v.Z)
        local maxH = Config.Speed + 8
        if horiz.Magnitude > maxH then
            hrp.AssemblyLinearVelocity = horiz.Unit * maxH + Vector3.new(0, v.Y, 0)
        end
    end

    clearForeignForces(hrp)
end

-- ===== SPIN =====
local spinAV
local function enableSpin()
    local hrp = getHRP(player)
    if not hrp then return end
    spinAV = Instance.new("BodyAngularVelocity")
    spinAV.MaxTorque = Vector3.new(0, 1e6, 0)
    spinAV.AngularVelocity = Vector3.new(0, Config.SpinSpeed, 0)
    spinAV.Parent = hrp
end

local function disableSpin()
    if spinAV then spinAV:Destroy() end
    spinAV = nil
end

local function updateSpin()
    if not Running or not Config.Spin then return end
    if spinAV then
        spinAV.AngularVelocity = Vector3.new(0, Config.SpinSpeed, 0)
    end
end

-- ===== CHAMELEON =====
local chameleonHue = 0
local chameleonHighlight = nil

local function disableChameleon()
    if chameleonHighlight then chameleonHighlight:Destroy() end
    chameleonHighlight = nil
end

local function enableChameleon()
    disableChameleon()
    local char = player.Character
    if not char then return end
    chameleonHighlight = Instance.new("Highlight")
    chameleonHighlight.FillTransparency = 0.3
    chameleonHighlight.OutlineTransparency = 0.4
    chameleonHighlight.FillColor = Color3.fromHSV(chameleonHue, 0.85, 1)
    chameleonHighlight.Parent = char
end

local function updateChameleon(dt)
    if not Running or not Config.Chameleon then return end
    chameleonHue = (chameleonHue + dt * 0.35) % 1
    local col = Color3.fromHSV(chameleonHue, 0.85, 1)
    if chameleonHighlight then
        chameleonHighlight.FillColor = col
        chameleonHighlight.OutlineColor = col
    end
end

-- ===== RAINBOW TRAIL =====
local trail, trailA0, trailA1
local trailHue = 0

local function disableTrail()
    if trail then trail:Destroy() end
    if trailA0 then trailA0:Destroy() end
    if trailA1 then trailA1:Destroy() end
    trail, trailA0, trailA1 = nil, nil, nil
end

local function enableTrail()
    disableTrail()
    local char = player.Character
    local hrp = getHRP(player)
    if not hrp then return end
    local head = char:FindFirstChild("Head") or hrp
    trailA0 = Instance.new("Attachment")
    trailA0.Position = Vector3.new(0, 1, 0)
    trailA0.Parent = head
    trailA1 = Instance.new("Attachment")
    trailA1.Position = Vector3.new(0, -1, 0)
    trailA1.Parent = hrp
    trail = Instance.new("Trail")
    trail.Attachment0 = trailA0
    trail.Attachment1 = trailA1
    trail.Lifetime = 0.7
    trail.LightEmission = 1
    trail.FaceCamera = true
    trail.Transparency = NumberSequence.new(0.15, 1)
    trail.Color = ColorSequence.new(Color3.fromHSV(trailHue, 1, 1))
    trail.Parent = hrp
end

local function updateTrail(dt)
    if not Running or not Config.Rainbow then return end
    trailHue = (trailHue + dt * 0.5) % 1
    if trail then
        trail.Color = ColorSequence.new(Color3.fromHSV(trailHue, 1, 1))
    end
end

-- ===== PLAYER ESP =====
local espData = {} -- [plr] = {hl, bb, char}
local espAcc = 0

local function espCleanup(plr)
    local d = espData[plr]
    if d then
        if d.hl then d.hl:Destroy() end
        if d.bb then d.bb:Destroy() end
        espData[plr] = nil
    end
end

local function espClearAll()
    for plr in pairs(espData) do
        espCleanup(plr)
    end
end

local function updateESP(dt)
    if not Running then return end
    espAcc += dt
    if espAcc < 0.25 then return end
    espAcc = 0

    if not Config.ESP then
        if next(espData) then espClearAll() end
        return
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            local d = espData[plr]
            if char and char.Parent and (not d or d.char ~= char) then
                espCleanup(plr)
                local hl = Instance.new("Highlight")
                hl.FillTransparency = 1
                hl.OutlineColor = Color3.fromRGB(120, 230, 140)
                hl.OutlineTransparency = 0.1
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char

                local bb = Instance.new("BillboardGui")
                bb.Size = UDim2.new(0, 140, 0, 34)
                bb.StudsOffset = Vector3.new(0, 3.2, 0)
                bb.AlwaysOnTop = true
                bb.MaxDistance = 2000
                bb.Adornee = char:FindFirstChild("Head") or char.PrimaryPart
                bb.Parent = char

                local label = make("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    Text = plr.Name,
                    TextColor3 = Color3.fromRGB(255, 255, 255),
                    TextSize = 13,
                    Font = Enum.Font.GothamBold,
                    TextStrokeTransparency = 0.4,
                }, bb)

                espData[plr] = {hl = hl, bb = bb, char = char, label = label}
            end
            -- расстояние в подписи
            d = espData[plr]
            if d and d.label and d.label.Parent then
                local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                local t = getHRP(plr)
                if hrp and t then
                    d.label.Text = plr.Name .. "  [" .. math.floor((hrp.Position - t.Position).Magnitude) .. "м]"
                end
            end
        end
    end
end

-- ===== FOLLOW =====
local followTarget = nil
local followAcc = 0

local function updateFollow(dt)
    if not Running or not Config.Follow then return end
    followAcc += dt
    if followAcc < 0.25 then return end
    followAcc = 0

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = getHRP(player)
    local t = followTarget and getHRP(followTarget)

    if not (t and hum and hrp) or followTarget.Parent == nil then
        if Config.Follow then
            Config.Follow = false
            if ToggleSync["Follow-режим"] then ToggleSync["Follow-режим"](false) end
            followTarget = nil
        end
        return
    end

    local dist = (hrp.Position - t.Position).Magnitude
    if dist > 5 then
        hum:MoveTo(t.Position)
    end
end

-- ===== ANTI-KICK =====
local antikickApplied = false

local function applyAntiKick()
    if antikickApplied then return end
    antikickApplied = true
    if type(hookmetamethod) == "function" and type(newcclosure) == "function" then
        pcall(function()
            local oldNamecall
            oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local method = (getnamecallmethod and getnamecallmethod()) or ""
                if self == player and method:lower() == "kick" then
                    return
                end
                return oldNamecall(self, ...)
            end))
        end)
    end
    if type(hookfunction) == "function" then
        pcall(function()
            hookfunction(player.Kick, function() return end)
        end)
    end
    print("[МЕНЮ] Anti-Kick активирован (локальная защита)")
end

-- ===== TELEPORT =====
local function tpTo(plr)
    local t, m = getHRP(plr), getHRP(player)
    if t and m then
        m.CFrame = t.CFrame * CFrame.new(0, 0, 3)
    end
end

local function tpCursor()
    local hrp = getHRP(player)
    if not hrp then return end
    local mouse = player:GetMouse()
    local pos = mouse.Hit.Position
    if pos and pos.Magnitude > 0 then
        hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0))
    end
end

local function tpUnderMouse()
    local mouse = player:GetMouse()
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {player.Character}
    local result = workspace:Raycast(mouse.UnitRay.Origin, mouse.UnitRay.Direction * 2000, params)
    if result then
        local model = result.Instance:FindFirstAncestorOfClass("Model")
        local plr = model and Players:GetPlayerFromCharacter(model)
        if plr then
            tpTo(plr)
            return true
        end
    end
    return false
end

-- ===== FOV =====
local function applyFOV()
    if not Running then return end
    Camera.FieldOfView = Config.FOVOn and Config.FOV or 70
end

-- ===== СБОРКА UI (можно пересобрать под другую тему) =====
local keyConn = nil
local swipeConns = {}
local buildUI -- forward

local function switchTheme(name)
    clearOld()
    THEME_NAME = name
    buildUI(name)
end

buildUI = function(themeName)
    local C = THEMES[themeName]

    if keyConn then keyConn:Disconnect() keyConn = nil end
    for _, c in ipairs(swipeConns) do c:Disconnect() end
    swipeConns = {}
    ToggleSync = {}

    local ScreenGui = make("ScreenGui", {Name = "XenoMenu", ResetOnSpawn = false, DisplayOrder = 999}, guiParent)

    local WIN_W, WIN_H = 580, 400

    local Window = make("CanvasGroup", {
        Size = UDim2.new(0, WIN_W, 0, WIN_H),
        Position = UDim2.new(0.5, -WIN_W / 2, 0.3, 0),
        BackgroundColor3 = C.Bg,
        GroupTransparency = 1,
        Active = true,
        Draggable = true,
    }, ScreenGui)
    make("UICorner", {CornerRadius = UDim.new(0, 16)}, Window)
    make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.25}, Window)
    make("UIGradient", {
        Color = ColorSequence.new(C.BgTop, C.BgBottom),
        Rotation = 90,
    }, Window)

    local FULL_SIZE = UDim2.new(0, WIN_W, 0, WIN_H)
    local TINY_SIZE = UDim2.new(0, WIN_W * 0.88, 0, WIN_H * 0.88)
    local FULL_POS  = UDim2.new(0.5, -WIN_W / 2, 0.3, 0)
    local savedPos = Window.Position

    local function openWindow()
        local pos = savedPos
        Window.Size = TINY_SIZE
        Window.Position = UDim2.new(pos.X.Scale, pos.X.Offset, pos.Y.Scale, pos.Y.Offset + 16)
        Window.GroupTransparency = 1
        TweenService:Create(Window, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = FULL_SIZE,
            Position = pos,
        }):Play()
        TweenService:Create(Window, TweenInfo.new(0.3), {GroupTransparency = 0}):Play()
    end

    local function shrinkWindow(dur, callback)
        savedPos = Window.Position
        local t = TweenService:Create(Window, TweenInfo.new(dur or 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
            Size = TINY_SIZE,
            GroupTransparency = 1,
        })
        t:Play()
        t.Completed:Once(callback or function() end)
    end

    -- ТОСТЫ (отдельный ScreenGui — не зависит от темы)
    local toastGui = make("ScreenGui", {Name = "XenoToasts", ResetOnSpawn = false, DisplayOrder = 1000}, guiParent)
    local toastHolder = make("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, 240, 0, 400),
        BackgroundTransparency = 1,
    }, toastGui)
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, toastHolder)

    local toastOrder = 0
    local function toast(msg)
        toastOrder += 1
        local t = make("CanvasGroup", {
            Size = UDim2.new(0, 220, 0, 34),
            BackgroundColor3 = C.ToastBg,
            LayoutOrder = toastOrder,
            GroupTransparency = 1,
        }, toastHolder)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, t)
        make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.4}, t)
        make("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -16, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            Text = msg,
            TextColor3 = C.Text,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, t)
        t.Position = UDim2.new(0, 40, 0, 0)
        TweenService:Create(t, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Position = UDim2.new(0, 0, 0, 0),
            GroupTransparency = 0,
        }):Play()
        task.delay(2.2, function()
            local fade = TweenService:Create(t, TweenInfo.new(0.3), {GroupTransparency = 1})
            fade:Play()
            fade.Completed:Once(function() t:Destroy() end)
        end)
    end

    -- ===== ШАПКА =====
    local TitleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, Window)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 18, 0, 0),
        Size = UDim2.new(1, -70, 1, 0),
        Text = "RAGDOLL",
        TextColor3 = C.Text,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, TitleBar)

    make("Frame", {
        Size = UDim2.new(1, -36, 0, 1),
        Position = UDim2.new(0, 18, 0, 48),
        BackgroundColor3 = C.Line,
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
    }, Window)

    local CloseBtn = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, 24),
        Size = UDim2.new(0, 26, 0, 26),
        BackgroundColor3 = C.Element,
        Text = "×",
        TextColor3 = C.TextDim,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
    }, TitleBar)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, CloseBtn)

    CloseBtn.MouseEnter:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.15), {BackgroundColor3 = C.Danger, TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)
    CloseBtn.MouseLeave:Connect(function()
        TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundColor3 = C.Element, TextColor3 = C.TextDim}):Play()
    end)

    -- ===== САЙДБАР =====
    local Sidebar = make("Frame", {
        Position = UDim2.new(0, 12, 0, 58),
        Size = UDim2.new(0, 158, 1, -96),
        BackgroundColor3 = C.Sidebar,
    }, Window)
    make("UICorner", {CornerRadius = UDim.new(0, 12)}, Sidebar)
    make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.55}, Sidebar)
    make("UIListLayout", {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, Sidebar)
    make("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, Sidebar)

    local tabOrder = {"Движение", "Защита", "Фишки", "Телепорт", "Кредиты"}
    local tabButtons = {}
    local tabDots = {}
    local tabPulseTweens = {}
    local Pages = {}
    local featureTab = {}
    local featureStates = {}

    -- ===== ПОИСК =====
    local SearchBox = make("TextBox", {
        Position = UDim2.new(0, 180, 0, 58),
        Size = UDim2.new(1, -192, 0, 30),
        BackgroundColor3 = C.Element,
        Text = "",
        PlaceholderText = "Поиск по функциям...",
        TextColor3 = C.Text,
        PlaceholderColor3 = C.Muted,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = false,
    }, Window)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, SearchBox)

    local Content = make("Frame", {
        Position = UDim2.new(0, 180, 0, 96),
        Size = UDim2.new(1, -192, 1, -108),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, Window)

    -- ===== СТАТУС-БАР =====
    local StatusBar = make("Frame", {
        Position = UDim2.new(0, 12, 1, -30),
        Size = UDim2.new(1, -24, 0, 22),
        BackgroundColor3 = C.Sidebar,
    }, Window)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, StatusBar)
    local statusLabel = make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
        Text = "...",
        TextColor3 = C.TextDim,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, StatusBar)

    local function statusString()
        local parts = {}
        local function add(label, on) table.insert(parts, label .. (on and " ON" or " OFF")) end
        add("Fly", Config.Fly)
        add("Noclip", Config.Noclip)
        add("AntiRag", Config.AntiRagdoll)
        add("AntiTouch", Config.AntiTouch)
        add("Spin", Config.Spin)
        add("Cham", Config.Chameleon)
        add("Trail", Config.Rainbow)
        add("ESP", Config.ESP)
        add("Follow", Config.Follow)
        add("FOV", Config.FOVOn)
        add("AntiKick", Config.AntiKick)
        return table.concat(parts, "  ·  ")
    end

    -- ===== ХОВЕР =====
    local function attachHover(btn)
        btn:SetAttribute("BaseColor", btn.BackgroundColor3)
        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = C.Hover}):Play()
        end)
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = btn:GetAttribute("BaseColor") or C.Element}):Play()
        end)
    end

    -- ===== ВКЛАДКИ =====
    local currentTab = nil
    local SearchItems = {} -- [pageCanvas] = {{name, el}}

    local function applyFilter(page)
        local query = string.lower(SearchBox.Text)
        local items = SearchItems[page]
        if not items then return end
        for _, it in ipairs(items) do
            if query == "" then
                it.el.Visible = true
            else
                it.el.Visible = string.find(string.lower(it.name), query, 1, true) ~= nil
            end
        end
    end

    local function switchTab(name)
        if currentTab == name then return end
        local oldPage = currentTab and Pages[currentTab] or nil
        currentTab = name
        local page = Pages[name]

        for tab, btn in pairs(tabButtons) do
            local selected = (tab == name)
            local stripe = btn:FindFirstChild("Stripe")
            TweenService:Create(btn, TweenInfo.new(0.2), {
                BackgroundColor3 = selected and C.Element2 or C.Element,
            }):Play()
            TweenService:Create(btn:FindFirstChildOfClass("TextLabel"), TweenInfo.new(0.2), {
                TextColor3 = selected and C.Text or C.TextDim,
            }):Play()
            if stripe then
                TweenService:Create(stripe, TweenInfo.new(0.25), {
                    Size = selected and UDim2.new(0, 3, 1, -8) or UDim2.new(0, 0, 1, -8),
                    BackgroundTransparency = selected and 0.15 or 1,
                }):Play()
            end
        end

        if oldPage then
            local t = TweenService:Create(oldPage, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                GroupTransparency = 1,
            })
            t.Completed:Once(function()
                oldPage.Visible = false
                oldPage.Position = UDim2.new(0, -20, 0, 38)
            end)
            t:Play()
        end

        task.delay(oldPage and 0.1 or 0, function()
            if not page then return end
            applyFilter(page)
            page.Visible = true
            page.GroupTransparency = 1
            page.Position = UDim2.new(0, 26, 0, 38)
            TweenService:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                GroupTransparency = 0,
                Position = UDim2.new(0, 0, 0, 38),
            }):Play()
        end)
    end

    local function switchTabRelative(step)
        for i, name in ipairs(tabOrder) do
            if name == currentTab then
                local idx = ((i - 1 + step) % #tabOrder) + 1
                switchTab(tabOrder[idx])
                return
            end
        end
    end

    local function updateTabDots()
        for tab in pairs(tabDots) do
            local active = false
            for feat, fTab in pairs(featureTab) do
                if fTab == tab and featureStates[feat] then
                    active = true
                    break
                end
            end
            local dot = tabDots[tab]
            if active then
                if not tabPulseTweens[tab] then
                    dot.BackgroundTransparency = 0
                    tabPulseTweens[tab] = TweenService:Create(dot, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
                        BackgroundTransparency = 0.75,
                    })
                    tabPulseTweens[tab]:Play()
                end
            else
                if tabPulseTweens[tab] then
                    tabPulseTweens[tab]:Cancel()
                    tabPulseTweens[tab] = nil
                end
                TweenService:Create(dot, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
            end
        end
    end

    local function addTab(name, order)
        local btn = make("TextButton", {
            Size = UDim2.new(1, -12, 0, 34),
            BackgroundColor3 = C.Element,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = order,
            ClipsDescendants = true,
        }, Sidebar)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, btn)

        local stripe = make("Frame", {
            Name = "Stripe",
            Size = UDim2.new(0, 0, 1, -8),
            Position = UDim2.new(0, 0, 0, 4),
            BackgroundColor3 = C.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, btn)
        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(1, 0)
        sc.Parent = stripe

        local dot = make("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.new(0, 6, 0, 6),
            BackgroundColor3 = C.Danger,
            BackgroundTransparency = 1,
        }, btn)
        local dc = Instance.new("UICorner")
        dc.CornerRadius = UDim.new(1, 0)
        dc.Parent = dot
        tabDots[name] = dot

        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 14, 0, 0),
            Size = UDim2.new(1, -24, 1, 0),
            Text = name,
            TextColor3 = C.TextDim,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, btn)

        attachHover(btn)
        btn.MouseButton1Click:Connect(function()
            switchTab(name)
        end)
        tabButtons[name] = btn

        local page = make("CanvasGroup", {
            Size = UDim2.new(1, 0, 1, -38),
            Position = UDim2.new(0, 0, 0, 38),
            BackgroundTransparency = 1,
            Visible = false,
            GroupTransparency = 1,
        }, Content)
        local scroll = make("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.Line,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, page)
        make("UIListLayout", {Padding = UDim.new(0, 6)}, scroll)
        make("UIPadding", {PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 2)}, scroll)

        Pages[name] = page
        SearchItems[page] = {}
        return scroll
    end

    -- ===== КОМПОНЕНТЫ =====
    local function register(page, name, el)
        table.insert(SearchItems[page], {name = name, el = el})
    end

    local function addToggle(parent, pageName, name, callback)
        local row = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = C.Element,
            Text = "",
            AutoButtonColor = false,
        }, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
        attachHover(row)

        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 14, 0, 0),
            Size = UDim2.new(1, -74, 1, 0),
            Text = name,
            TextColor3 = C.Text,
            TextSize = 14,
            Font = Enum.Font.Gotham,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, row)

        local pill = make("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -12, 0.5, 0),
            Size = UDim2.new(0, 40, 0, 20),
            BackgroundColor3 = C.Element2,
        }, row)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, pill)
        make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.5}, pill)

        local knob = make("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 3, 0.5, 0),
            Size = UDim2.new(0, 14, 0, 14),
            BackgroundColor3 = C.Muted,
        }, pill)
        make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

        local state = false
        local function render()
            TweenService:Create(pill, TweenInfo.new(0.25), {
                BackgroundColor3 = state and C.PillOn or C.Element2,
            }):Play()
            TweenService:Create(knob, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                BackgroundColor3 = state and C.KnobOn or C.Muted,
            }):Play()
        end

        local function set(s, silent)
            state = s
            render()
            featureStates[name] = s
            updateTabDots()
            if not silent then
                toast(name .. ": " .. (s and "ВКЛ" or "ВЫКЛ"))
            end
            if callback then callback(s) end
        end

        row.MouseButton1Click:Connect(function()
            if not Running then return end
            set(not state)
        end)

        ToggleSync[name] = function(s)
            set(s, true)
        end

        featureTab[name] = pageName
        featureStates[name] = false
        register(parent, name, row)
        render()
        return row
    end

    local function addSlider(parent, name, min, max, default, callback)
        local holder = make("Frame", {Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = C.Element}, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, holder)

        make("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.new(0, 14, 0, 5),
            Size = UDim2.new(1, -24, 0, 18),
            Text = string.upper(name),
            TextColor3 = C.TextDim,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
        }, holder)

        local box = make("TextBox", {
            Position = UDim2.new(0, 14, 0, 25),
            Size = UDim2.new(1, -28, 0, 22),
            BackgroundColor3 = C.Element2,
            Text = tostring(default),
            TextColor3 = C.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            PlaceholderText = min .. " – " .. max,
            ClearTextOnFocus = false,
        }, holder)
        make("UICorner", {CornerRadius = UDim.new(0, 8)}, box)

        box.Focused:Connect(function()
            TweenService:Create(box, TweenInfo.new(0.15), {BackgroundColor3 = C.Hover}):Play()
        end)
        box.FocusLost:Connect(function()
            TweenService:Create(box, TweenInfo.new(0.15), {BackgroundColor3 = C.Element2}):Play()
            if not Running then return end
            local n = tonumber(box.Text)
            if n then
                n = math.clamp(n, min, max)
                box.Text = tostring(n)
                if callback then callback(n) end
            else
                box.Text = tostring(default)
            end
        end)
        register(parent, name, holder)
        return holder
    end

    local function addButton(parent, text, callback)
        local btn = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = C.Element,
            Text = text,
            TextColor3 = C.Text,
            TextSize = 13,
            Font = Enum.Font.Gotham,
            AutoButtonColor = false,
        }, parent)
        make("UICorner", {CornerRadius = UDim.new(0, 10)}, btn)
        make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.6}, btn)
        attachHover(btn)
        btn.MouseButton1Click:Connect(function()
            if Running then callback() end
        end)
        register(parent, text, btn)
        return btn
    end

    local function addNote(parent, text)
        local lbl = make("TextLabel", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = C.TextDim,
            TextSize = 12,
            Font = Enum.Font.Gotham,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, parent)
        register(parent, text, lbl)
        return lbl
    end

    -- ===== ТЕЛЕПОРТ-СПИСОК =====
    local tpRows = {}

    local function refreshPlayers(tpList)
        for _, r in ipairs(tpRows) do r:Destroy() end
        tpRows = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= player then
                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.Element}, tpList)
                make("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
                local lbl = make("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 14, 0, 0),
                    Size = UDim2.new(1, -110, 1, 0),
                    Text = plr.Name,
                    TextColor3 = C.Text,
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                }, row)

                local btnFollow = make("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.new(0, 32, 0, 24),
                    BackgroundColor3 = C.Element2,
                    Text = "◎",
                    TextColor3 = C.Text,
                    TextSize = 14,
                    Font = Enum.Font.GothamBold,
                    AutoButtonColor = false,
                }, row)
                make("UICorner", {CornerRadius = UDim.new(0, 7)}, btnFollow)
                attachHover(btnFollow)

                local btnTo = make("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -46, 0.5, 0),
                    Size = UDim2.new(0, 32, 0, 24),
                    BackgroundColor3 = C.Element2,
                    Text = "→",
                    TextColor3 = C.Text,
                    TextSize = 14,
                    Font = Enum.Font.GothamBold,
                    AutoButtonColor = false,
                }, row)
                make("UICorner", {CornerRadius = UDim.new(0, 7)}, btnTo)
                attachHover(btnTo)

                btnTo.MouseButton1Click:Connect(function()
                    if Running then tpTo(plr) end
                end)

                btnFollow.MouseButton1Click:Connect(function()
                    if not Running then return end
                    if followTarget == plr and Config.Follow then
                        followTarget = nil
                        Config.Follow = false
                        btnFollow.BackgroundColor3 = C.Element2
                        lbl.TextColor3 = C.Text
                    else
                        followTarget = plr
                        Config.Follow = true
                        btnFollow.BackgroundColor3 = C.Danger
                        lbl.TextColor3 = C.Accent
                    end
                    if ToggleSync["Follow-режим"] then ToggleSync["Follow-режим"](Config.Follow) end
                end)

                table.insert(tpRows, row)
            end
        end
    end

    -- ===== НАПОЛНЕНИЕ СТРАНИЦ =====
    local movePage = addTab("Движение", 1)
    local protPage = addTab("Защита", 2)
    local funPage  = addTab("Фишки", 3)
    local tpPage   = addTab("Телепорт", 4)
    local credPage = addTab("Кредиты", 5)

    -- ДВИЖЕНИЕ
    addToggle(movePage, "Движение", "Fly (G)", function(state)
        Config.Fly = state
        if state then enableFly() else disableFly() end
    end)
    addSlider(movePage, "FlySpeed", 10, 500, Config.FlySpeed, function(v) Config.FlySpeed = v end)
    addSlider(movePage, "Speed", 16, 200, Config.Speed, function(v) Config.Speed = v end)
    addSlider(movePage, "JumpPower", 50, 300, Config.JumpPower, function(v) Config.JumpPower = v end)
    addToggle(movePage, "Движение", "Noclip (N)", function(state)
        Config.Noclip = state
    end)

    -- ЗАЩИТА
    addToggle(protPage, "Защита", "AntiRagdoll (R)", function(state)
        Config.AntiRagdoll = state
        if state then applyAntiRagdollOnce() end
    end)
    addToggle(protPage, "Защита", "AntiTouch (T)", function(state)
        Config.AntiTouch = state
    end)
    addToggle(protPage, "Защита", "Anti-Kick", function(state)
        Config.AntiKick = state
        if state then applyAntiKick() end
    end)
    addNote(protPage, "T — сквозь игроков, никто не сможет сдвинуть/толкнуть/прилепить тебя. Anti-Kick — блокирует локальный кик (серверную защиту он не отменяет).")

    -- ФИШКИ
    addToggle(funPage, "Фишки", "Spin (волчок)", function(state)
        Config.Spin = state
        if state then enableSpin() else disableSpin() end
    end)
    addSlider(funPage, "SpinSpeed", 5, 100, Config.SpinSpeed, function(v) Config.SpinSpeed = v end)
    addToggle(funPage, "Фишки", "Chameleon", function(state)
        Config.Chameleon = state
        if state then enableChameleon() else disableChameleon() end
    end)
    addToggle(funPage, "Фишки", "Rainbow Trail", function(state)
        Config.Rainbow = state
        if state then enableTrail() else disableTrail() end
    end)
    addToggle(funPage, "Фишки", "Player ESP", function(state)
        Config.ESP = state
        if not state then espClearAll() end
    end)
    addToggle(funPage, "Фишки", "FOV Changer", function(state)
        Config.FOVOn = state
    end)
    addSlider(funPage, "FOV", 30, 120, Config.FOV, function(v) Config.FOV = v end)

    -- ТЕЛЕПОРТ
    addButton(tpPage, "Телепорт к курсору (X)", function()
        tpCursor()
    end)
    addNote(tpPage, "Q — телепорт к игроку, на которого смотришь. Кнопка ◎ у ника — Follow-режим (ходить за игроком), повторное нажатие выключает.")
    local tpListFrame = make("Frame", {Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 1}, tpPage)
    local tpList
    local refreshBtn = addButton(tpPage, "Обновить список игроков", function()
        if tpList then refreshPlayers(tpList) end
    end)
    -- список вставляем после кнопки: создадим скролл-контейнер прямо в странице
    tpList = make("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.Y,
    }, tpPage)
    make("UIListLayout", {Padding = UDim.new(0, 6)}, tpList)
    refreshPlayers(tpList)

    -- КРЕДИТЫ
    local credCard = make("Frame", {
        Size = UDim2.new(1, 0, 0, 160),
        BackgroundColor3 = C.Element,
    }, credPage)
    make("UICorner", {CornerRadius = UDim.new(0, 12)}, credCard)
    make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.6}, credCard)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 12),
        Size = UDim2.new(1, -28, 0, 22),
        Text = "СОЗДАТЕЛЬ",
        TextColor3 = C.Accent,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, credCard)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 40),
        Size = UDim2.new(1, -28, 0, 22),
        Text = "Telegram: KANEKANKAN",
        TextColor3 = C.Text,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, credCard)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 66),
        Size = UDim2.new(1, -28, 0, 22),
        Text = "Roblox: KANEKANKAN",
        TextColor3 = C.Text,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, credCard)

    local themeBtn = make("TextButton", {
        Position = UDim2.new(0, 14, 0, 100),
        Size = UDim2.new(1, -28, 0, 32),
        BackgroundColor3 = C.Element2,
        Text = (THEME_NAME == "DARK") and "🌙 Сейчас: тёмная — переключить на светлую" or "☀ Сейчас: светлая — переключить на тёмную",
        TextColor3 = C.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, credCard)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, themeBtn)
    attachHover(themeBtn)
    themeBtn.MouseButton1Click:Connect(function()
        switchTheme(THEME_NAME == "DARK" and "LIGHT" or "DARK")
    end)

    -- ===== ПОИСК =====
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        if currentTab and Pages[currentTab] then
            applyFilter(Pages[currentTab])
        end
    end)

    -- ===== СВАЙП ВКЛАДОК =====
    local swipeStartX, swiping, lastX = nil, false, nil
    table.insert(swipeConns, Content.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            swiping = true
            swipeStartX = input.Position.X
            lastX = swipeStartX
        end
    end))
    table.insert(swipeConns, UIS.InputChanged:Connect(function(input)
        if swiping and input.UserInputType == Enum.UserInputType.MouseMovement then
            lastX = input.Position.X
        end
    end))
    table.insert(swipeConns, UIS.InputEnded:Connect(function(input)
        if swiping and input.UserInputType == Enum.UserInputType.MouseButton1 then
            swiping = false
            local dx = (lastX or swipeStartX) - swipeStartX
            if math.abs(dx) > 90 then
                switchTabRelative(dx < 0 and 1 or -1)
            end
        end
    end))

    -- ===== КЛАВИШИ =====
    keyConn = UIS.InputBegan:Connect(function(input, processed)
        if not Running or processed then return end
        if input.KeyCode == Enum.KeyCode.G then
            Config.Fly = not Config.Fly
            ToggleSync["Fly (G)"](Config.Fly)
            if Config.Fly then enableFly() else disableFly() end
        elseif input.KeyCode == Enum.KeyCode.N then
            Config.Noclip = not Config.Noclip
            ToggleSync["Noclip (N)"](Config.Noclip)
        elseif input.KeyCode == Enum.KeyCode.R then
            Config.AntiRagdoll = not Config.AntiRagdoll
            ToggleSync["AntiRagdoll (R)"](Config.AntiRagdoll)
            if Config.AntiRagdoll then applyAntiRagdollOnce() end
        elseif input.KeyCode == Enum.KeyCode.T then
            Config.AntiTouch = not Config.AntiTouch
            ToggleSync["AntiTouch (T)"](Config.AntiTouch)
        elseif input.KeyCode == Enum.KeyCode.Q then
            if not tpUnderMouse() then toast("Q: под прицелом нет игрока") end
        elseif input.KeyCode == Enum.KeyCode.X then
            tpCursor()
        elseif input.KeyCode == Enum.KeyCode.RightControl then
            if Window.Visible then
                shrinkWindow(0.25, function() Window.Visible = false end)
            else
                Window.Visible = true
                openWindow()
            end
        end
    end)

    CloseBtn.MouseButton1Click:Connect(function()
        if not Running then return end
        Running = false

        Config.Fly = false
        Config.Noclip = false
        Config.AntiRagdoll = false
        Config.AntiTouch = false
        Config.Spin = false
        Config.Chameleon = false
        Config.Rainbow = false
        Config.ESP = false
        Config.Follow = false
        Config.FOVOn = false
        Config.Speed = 16
        Config.JumpPower = 50

        disableFly()
        disableSpin()
        disableTrail()
        disableChameleon()
        espClearAll()
        resetCharacterPhysics(player.Character)

        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                pcall(function()
                    hum:SetStateEnabled(Enum.HumanoidStateType.Physics, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
                end)
            end
        end

        if heartbeatConn then heartbeatConn:Disconnect() end
        shrinkWindow(0.2, function()
            ScreenGui:Destroy()
            if toastGui then toastGui:Destroy() end
        end)
        print("[МЕНЮ] Закрыто, весь функционал отключён")
    end)

    task.delay(0.25, function()
        switchTab("Движение")
    end)

    openWindow()
end

-- ===== ГЛАВНЫЙ ЦИКЛ =====
local statusAcc = 0
local fovConn
heartbeatConn = RunService.Heartbeat:Connect(function(dt)
    if not Running then return end
    updateFly()
    applySpeed()
    updateNoclip()
    updateAntiRagdoll()
    updateAntiTouch(dt)
    updateSpin()
    updateChameleon(dt)
    updateTrail(dt)
    updateESP(dt)
    updateFollow(dt)
    applyFOV()

    statusAcc += dt
    if statusAcc > 0.5 then
        statusAcc = 0
    end
end)

-- обновление статус-бара отдельным лёгким циклом (не мешает физике)
task.spawn(function()
    while Running do
        task.wait(0.5)
        if statusLabel and statusLabel.Parent then
            statusLabel.Text = statusString()
        end
    end
end)

-- ===== РЕСПАВН =====
player.CharacterAdded:Connect(function(char)
    if not Running then return end
    task.wait(0.5)
    jointTemplate = {}
    saveTemplate(char)
    if Config.Fly then disableFly(); enableFly() end
    if Config.Spin then disableSpin(); enableSpin() end
    if Config.Rainbow then enableTrail() end
    if Config.AntiRagdoll then applyAntiRagdollOnce() end
    if Config.Chameleon then enableChameleon() end
    otherPartsCache = {}
end)

buildUI(THEME_NAME)

print("[МЕНЮ] ГОТОВО v14 — G=Fly, N=Noclip, R=AntiRagdoll, T=AntiTouch, Q=ТП по прицелу, X=ТП по курсору, RightControl=свернуть")
