-- МЕНЮ ДЛЯ RAGDOLL ENGINE (Xeno) v6
-- Fly / Noclip / AntiRagdoll / AntiTouch / Spin / Chameleon / RainbowTrail / Teleport+Bring
print("[МЕНЮ] Скрипт запустился")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local player = Players.LocalPlayer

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

local old = guiParent:FindFirstChild("XenoMenu")
if old then old:Destroy() end

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do
        inst[k] = v
    end
    inst.Parent = parent
    return inst
end

-- ===== ПАЛИТРА =====
local C = {
    Bg       = Color3.fromRGB(18, 18, 28),
    Bar      = Color3.fromRGB(28, 28, 44),
    Element  = Color3.fromRGB(36, 36, 54),
    Element2 = Color3.fromRGB(46, 46, 68),
    Accent   = Color3.fromRGB(125, 90, 255),
    AccentOn = Color3.fromRGB(80, 190, 120),
    Danger   = Color3.fromRGB(200, 60, 70),
    Text     = Color3.fromRGB(235, 235, 245),
    TextDim  = Color3.fromRGB(150, 150, 180),
}

-- ===== ОКНО =====
local ScreenGui = make("ScreenGui", {Name = "XenoMenu", ResetOnSpawn = false, DisplayOrder = 999}, guiParent)

local Frame = make("Frame", {
    Size = UDim2.new(0, 310, 0, 480),
    Position = UDim2.new(0.5, -155, 0.3, 0),
    BackgroundColor3 = C.Bg,
    Active = true,
    Draggable = true,
}, ScreenGui)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, Frame)
make("UIStroke", {Color = C.Accent, Thickness = 1, Transparency = 0.35}, Frame)

local TitleBar = make("Frame", {Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = C.Bar}, Frame)
make("UICorner", {CornerRadius = UDim.new(0, 14)}, TitleBar)
make("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(120, 80, 255), Color3.fromRGB(255, 90, 160)),
    Rotation = 15,
}, TitleBar)

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 0),
    Size = UDim2.new(1, -60, 1, 0),
    Text = "🧸 RAGDOLL ENGINE",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)

local CloseBtn = make("TextButton", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(1, -36, 0, 6),
    BackgroundColor3 = C.Danger,
    Text = "✕",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextSize = 14,
    Font = Enum.Font.GothamBold,
}, TitleBar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, CloseBtn)

local list = make("ScrollingFrame", {
    Size = UDim2.new(1, -16, 1, -52),
    Position = UDim2.new(0, 8, 0, 48),
    BackgroundTransparency = 1,
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = C.Accent,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, Frame)
make("UIListLayout", {Padding = UDim.new(0, 6)}, list)
make("UIPadding", {PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2)}, list)

-- ===== СОСТОЯНИЕ =====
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
}
local ToggleSync = {}

-- ===== КОМПОНЕНТЫ МЕНЮ =====
local function addSection(name)
    make("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20),
        Text = name,
        TextColor3 = C.TextDim,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, list)
end

local function addToggle(name, callback)
    local row = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.Element,
        Text = "",
        AutoButtonColor = false,
    }, list)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -70, 1, 0),
        Text = name,
        TextColor3 = C.Text,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local pill = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 38, 0, 20),
        BackgroundColor3 = C.Element2,
    }, row)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, pill)

    local knob = make("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 2, 0.5, 0),
        Size = UDim2.new(0, 16, 0, 16),
        BackgroundColor3 = C.TextDim,
    }, pill)
    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    local state = false
    local function render()
        pill.BackgroundColor3 = state and C.AccentOn or C.Element2
        knob.BackgroundColor3 = state and Color3.fromRGB(255, 255, 255) or C.TextDim
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = state and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        }):Play()
    end

    row.MouseButton1Click:Connect(function()
        if not Running then return end
        state = not state
        render()
        if callback then callback(state) end
    end)

    ToggleSync[name] = function(s)
        state = s
        render()
    end
    render()
    return row
end

local function addSlider(name, min, max, default, callback)
    local holder = make("Frame", {Size = UDim2.new(1, 0, 0, 50), BackgroundColor3 = C.Element}, list)
    make("UICorner", {CornerRadius = UDim.new(0, 8)}, holder)

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 3),
        Size = UDim2.new(1, -20, 0, 18),
        Text = name,
        TextColor3 = C.TextDim,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, holder)

    local box = make("TextBox", {
        Position = UDim2.new(0, 12, 0, 22),
        Size = UDim2.new(1, -24, 0, 22),
        BackgroundColor3 = C.Element2,
        Text = tostring(default),
        TextColor3 = C.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        PlaceholderText = min .. " – " .. max,
        ClearTextOnFocus = false,
    }, holder)
    make("UICorner", {CornerRadius = UDim.new(0, 6)}, box)

    box.FocusLost:Connect(function()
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
    return holder
end

-- ===== FLY =====
local flyBV, flyGyro
local function enableFly()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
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
            pcall(function() part.CollisionGroup = "Default" end)
        end
    end
end

local function disableFly()
    if flyBV then flyBV:Destroy() end
    if flyGyro then flyGyro:Destroy() end
    flyBV, flyGyro = nil, nil
    resetCharacterPhysics(player.Character)
end

local function updateFly()
    if not Running or not Config.Fly then return end
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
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
    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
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
    print("[МЕНЮ] Шаблон суставов сохранён: " .. #jointTemplate)
end

local function reJoints(char)
    if #jointTemplate == 0 then return end

    local existing = {}
    for _, j in ipairs(char:GetDescendants()) do
        if j:IsA("Motor6D") then
            existing[j.Name] = true
            if not j.Enabled then
                j.Enabled = true
            end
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
        pcall(function()
            hum:ChangeState(Enum.HumanoidStateType.Running)
        end)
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

local function clearForeignForces(hrp)
    if not hrp then return end
    for _, d in ipairs(hrp:GetChildren()) do
        if d:IsA("BodyVelocity")
        or d:IsA("BodyForce")
        or d:IsA("BodyPosition")
        or d:IsA("LinearVelocity")
        or d:IsA("AlignPosition")
        or d:IsA("VectorForce") then
            if not (Config.Fly and (d == flyBV or d == flyGyro)) then
                d:Destroy()
            end
        end
    end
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

-- ===== ANTI-TOUCH v2 =====
local function applyAntiTouch(char)
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Massless = true
            part.CustomPhysicalProperties = PhysicalProperties.new(0.01, 0.01, 0.01, 0.01, 0.01)
        end
    end
    pcall(function()
        if not PhysicsService:CollisionGroupGetRegistered("XenoGhost") then
            PhysicsService:RegisterCollisionGroup("XenoGhost")
        end
        PhysicsService:CollisionGroupSetCollidable("XenoGhost", "Default", false)
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CollisionGroup = "XenoGhost"
            end
        end
    end)
end

local function updateAntiTouch()
    if not Running or not Config.AntiTouch then return end
    local char = player.Character
    if not char then return end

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

    clearForeignForces(char:FindFirstChild("HumanoidRootPart"))
end

-- ===== SPIN =====
local spinAV
local function enableSpin()
    local char = player.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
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

-- ===== CHAMELEON v3: Highlight поверх всего персонажа =====
local chameleonHue = 0
local chameleonHighlight = nil

local function enableChameleon()
    disableChameleon()
    local char = player.Character
    if not char then return end
    chameleonHighlight = Instance.new("Highlight")
    chameleonHighlight.FillTransparency = 0.3
    chameleonHighlight.OutlineTransparency = 0.4
    chameleonHighlight.FillColor = Color3.fromHSV(chameleonHue, 0.85, 1)
    chameleonHighlight.Parent = char
    print("[МЕНЮ] Chameleon включён")
end

local function disableChameleon()
    if chameleonHighlight then chameleonHighlight:Destroy() end
    chameleonHighlight = nil
end

local function updateChameleon(dt)
    if not Running or not Config.Chameleon then return end
    chameleonHue = (chameleonHue + dt * 0.35) % 1  -- полный круг цвета за ~3 секунды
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
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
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

-- ===== ТЕЛЕПОРТ + ПРИТЯЖЕНИЕ =====
local function getHRP(plr)
    local c = plr.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function tpTo(plr)
    local t, m = getHRP(plr), getHRP(player)
    if t and m then
        m.CFrame = t.CFrame * CFrame.new(0, 0, 3)
    end
end

-- Непрерывное притяжение: каждый кадр тащим цель к себе и гасим её скорость
local bringing = {}

local function updateBring()
    if not Running then return end
    for plr in pairs(bringing) do
        local t, m = getHRP(plr), getHRP(player)
        if not t or not m or plr.Parent == nil then
            bringing[plr] = nil
        else
            pcall(function()
                t.CFrame = m.CFrame * CFrame.new(0, 0, -3)
                t.AssemblyLinearVelocity = Vector3.zero
                t.AssemblyAngularVelocity = Vector3.zero
            end)
        end
    end
end

local tpRows = {}
local function refreshPlayers()
    for _, r in ipairs(tpRows) do r:Destroy() end
    tpRows = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local row = make("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Element}, list)
            make("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -130, 1, 0),
                Text = plr.Name,
                TextColor3 = C.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, row)

            -- Кнопка притяжения (toggle)
            local btnBring = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.new(0, 34, 0, 24),
                BackgroundColor3 = C.Element2,
                Text = "⬇",
                TextColor3 = C.Text,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
            }, row)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, btnBring)

            -- Кнопка телепорта к игроку
            local btnTo = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -48, 0.5, 0),
                Size = UDim2.new(0, 34, 0, 24),
                BackgroundColor3 = C.Accent,
                Text = "→",
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 14,
                Font = Enum.Font.GothamBold,
            }, row)
            make("UICorner", {CornerRadius = UDim.new(0, 6)}, btnTo)

            btnTo.MouseButton1Click:Connect(function()
                if Running then tpTo(plr) end
            end)
            btnBring.MouseButton1Click:Connect(function()
                if not Running then return end
                if bringing[plr] then
                    bringing[plr] = nil
                    btnBring.BackgroundColor3 = C.Element2
                else
                    bringing[plr] = true
                    btnBring.BackgroundColor3 = C.Danger
                end
            end)

            table.insert(tpRows, row)
        end
    end
end

Players.PlayerRemoving:Connect(function(plr)
    bringing[plr] = nil
end)

-- ===== НАПОЛНЕНИЕ МЕНЮ =====
addSection("ДВИЖЕНИЕ")

addToggle("Fly (G)", function(state)
    Config.Fly = state
    if state then enableFly() else disableFly() end
end)

addSlider("FlySpeed", 10, 500, Config.FlySpeed, function(v)
    Config.FlySpeed = v
end)

addSlider("Speed", 16, 200, Config.Speed, function(v)
    Config.Speed = v
end)

addSlider("JumpPower", 50, 300, Config.JumpPower, function(v)
    Config.JumpPower = v
end)

addToggle("Noclip (N)", function(state)
    Config.Noclip = state
end)

addSection("ЗАЩИТА")

addToggle("AntiRagdoll (R)", function(state)
    Config.AntiRagdoll = state
    if state then applyAntiRagdollOnce() end
end)

addToggle("AntiTouch (T)", function(state)
    Config.AntiTouch = state
    if state then
        local char = player.Character
        if char then applyAntiTouch(char) end
    else
        local char = player.Character
        if char then resetCharacterPhysics(char) end
    end
end)

addSection("ФИШКИ")

addToggle("Spin (волчок)", function(state)
    Config.Spin = state
    if state then enableSpin() else disableSpin() end
end)

addSlider("SpinSpeed", 5, 100, Config.SpinSpeed, function(v)
    Config.SpinSpeed = v
end)

addToggle("Chameleon", function(state)
    Config.Chameleon = state
    if state then enableChameleon() else disableChameleon() end
end)

addToggle("Rainbow Trail", function(state)
    Config.Rainbow = state
    if state then enableTrail() else disableTrail() end
end)

addSection("ТЕЛЕПОРТ")

local refreshBtn = make("TextButton", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundColor3 = C.Element,
    Text = "🔄  Обновить список игроков",
    TextColor3 = C.Text,
    TextSize = 13,
    Font = Enum.Font.Gotham,
}, list)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, refreshBtn)
refreshBtn.MouseButton1Click:Connect(function()
    if Running then refreshPlayers() end
end)

make("TextLabel", {
    BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 16),
    Text = "→ = тебе к нему   ⬇ = тащит его к тебе",
    TextColor3 = C.TextDim,
    TextSize = 11,
    Font = Enum.Font.Gotham,
}, list)

refreshPlayers()

-- ===== ЦИКЛ =====
local heartbeatConn
heartbeatConn = RunService.Heartbeat:Connect(function(dt)
    if not Running then return end
    updateFly()
    applySpeed()
    updateNoclip()
    updateAntiRagdoll()
    updateAntiTouch()
    updateSpin()
    updateChameleon(dt)
    updateTrail(dt)
    updateBring()
end)

-- ===== КЛАВИШИ =====
UIS.InputBegan:Connect(function(input, processed)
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
        if Config.AntiTouch then
            local char = player.Character
            if char then applyAntiTouch(char) end
        else
            local char = player.Character
            if char then resetCharacterPhysics(char) end
        end
    elseif input.KeyCode == Enum.KeyCode.RightControl then
        Frame.Visible = not Frame.Visible
    end
end)

-- ===== ПОЛНОЕ ЗАКРЫТИЕ =====
CloseBtn.MouseButton1Click:Connect(function()
    Running = false

    Config.Fly = false
    Config.Noclip = false
    Config.AntiRagdoll = false
    Config.AntiTouch = false
    Config.Spin = false
    Config.Chameleon = false
    Config.Rainbow = false
    Config.Speed = 16
    Config.JumpPower = 50

    disableFly()
    disableSpin()
    disableTrail()
    disableChameleon()
    bringing = {}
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
    ScreenGui:Destroy()
    print("[МЕНЮ] Закрыто, весь функционал отключён")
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
    if Config.AntiTouch then applyAntiTouch(char) end
    if Config.Chameleon then enableChameleon() end
end)

print("[МЕНЮ] ГОТОВО v6 — G=Fly, N=Noclip, R=AntiRagdoll, T=AntiTouch, RightControl=свернуть")
