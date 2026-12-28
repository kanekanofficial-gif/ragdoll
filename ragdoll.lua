-- МЕНЮ ДЛЯ RAGDOLL ENGINE (Xeno) v13 — фикс фризов, позиция окна, кредиты
print("[МЕНЮ] Скрипт запустился")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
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
}

-- ===== ОКНО =====
local ScreenGui = make("ScreenGui", {Name = "XenoMenu", ResetOnSpawn = false, DisplayOrder = 999}, guiParent)

local WIN_W, WIN_H = 580, 380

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

-- ===== АНИМАЦИИ ОКНА (позиция запоминается) =====
local FULL_SIZE = UDim2.new(0, WIN_W, 0, WIN_H)
local TINY_SIZE = UDim2.new(0, WIN_W * 0.88, 0, WIN_H * 0.88)
local savedPos = Window.Position -- где окно было до сворачивания

local function openWindow()
    -- разворачиваемся на том месте, где окно свернули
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
    savedPos = Window.Position -- запоминаем текущее место
    local t = TweenService:Create(Window, TweenInfo.new(dur or 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
        Size = TINY_SIZE,
        GroupTransparency = 1,
    })
    t:Play()
    t.Completed:Once(callback or function() end)
end

-- ===== ШАПКА =====
local TitleBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundTransparency = 1,
}, Window)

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
    Size = UDim2.new(0, 158, 1, -70),
    BackgroundColor3 = C.Sidebar,
}, Window)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, Sidebar)
make("UIStroke", {Color = C.Line, Thickness = 1, Transparency = 0.55}, Sidebar)

make("UIListLayout", {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, Sidebar)
make("UIPadding", {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8)}, Sidebar)

local tabButtons = {}
local Pages = {}

-- ===== КОНТЕНТ =====
local Content = make("Frame", {
    Position = UDim2.new(0, 180, 0, 58),
    Size = UDim2.new(1, -192, 1, -70),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, Window)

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
            oldPage.Position = UDim2.new(0, -20, 0, 0)
        end)
        t:Play()
    end

    task.delay(oldPage and 0.1 or 0, function()
        if not page then return end
        page.Visible = true
        page.GroupTransparency = 1
        page.Position = UDim2.new(0, 26, 0, 0)
        TweenService:Create(page, TweenInfo.new(0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            GroupTransparency = 0,
            Position = UDim2.new(0, 0, 0, 0),
        }):Play()
    end)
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

    make("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 14, 0, 0),
        Size = UDim2.new(1, -20, 1, 0),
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
        Size = UDim2.new(1, 0, 1, 0),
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
    return scroll
end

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

-- ===== КОМПОНЕНТЫ =====
local function addToggle(parent, name, callback)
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
            BackgroundColor3 = state and C.Accent or C.Element2,
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
            BackgroundColor3 = state and C.Bg or C.Muted,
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
    return btn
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

-- ===== ANTI-TOUCH v4: без фризов =====
-- Работает раз в 0.1 сек и по кэшированному списку частей чужих персонажей.
-- Кэш перестраивается только когда у игрока сменился персонаж, а не каждый кадр.
local antiTouchAcc = 0
local otherPartsCache = {} -- [characterModel] = {части}

local function rebuildCache(oc)
    local parts = {}
    for _, part in ipairs(oc:GetDescendants()) do
        if part:IsA("BasePart") then
            table.insert(parts, part)
        end
    end
    otherPartsCache[oc] = parts
end

local function updateAntiTouch(dt)
    if not Running or not Config.AntiTouch then return end
    antiTouchAcc += dt
    if antiTouchAcc < 0.1 then return end -- троттлинг: 10 раз в секунду вместо 60+
    antiTouchAcc = 0

    local char = player.Character

    -- 1) Сквозь чужих игроков (по кэшу)
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local oc = other.Character
            if oc and oc.Parent then
                local parts = otherPartsCache[oc]
                if not parts then
                    rebuildCache(oc)
                    parts = otherPartsCache[oc]
                end
                for _, part in ipairs(parts) do
                    if part.Parent then
                        part.CanCollide = false
                    end
                end
            end
        end
    end

    -- чистим кэш от исчезнувших персонажей
    for oc in pairs(otherPartsCache) do
        if not oc.Parent then
            otherPartsCache[oc] = nil
        end
    end

    if not char then return end

    -- 2) Срыв липучек и гашение touch-событий на своём теле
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

-- ===== ТЕЛЕПОРТ =====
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

local tpList
local tpRows = {}

local function refreshPlayers()
    if not tpList then return end
    for _, r in ipairs(tpRows) do r:Destroy() end
    tpRows = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local row = make("Frame", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.Element}, tpList)
            make("UICorner", {CornerRadius = UDim.new(0, 10)}, row)
            make("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0, 0),
                Size = UDim2.new(1, -60, 1, 0),
                Text = plr.Name,
                TextColor3 = C.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, row)

            local btnTo = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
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

            table.insert(tpRows, row)
        end
    end
end

-- ===== ВКЛАДКИ =====
local movePage = addTab("Движение", 1)
local protPage = addTab("Защита", 2)
local funPage  = addTab("Фишки", 3)
local tpPage   = addTab("Телепорт", 4)
local credPage = addTab("Кредиты", 5)

-- ДВИЖЕНИЕ
addToggle(movePage, "Fly (G)", function(state)
    Config.Fly = state
    if state then enableFly() else disableFly() end
end)
addSlider(movePage, "FlySpeed", 10, 500, Config.FlySpeed, function(v) Config.FlySpeed = v end)
addSlider(movePage, "Speed", 16, 200, Config.Speed, function(v) Config.Speed = v end)
addSlider(movePage, "JumpPower", 50, 300, Config.JumpPower, function(v) Config.JumpPower = v end)
addToggle(movePage, "Noclip (N)", function(state)
    Config.Noclip = state
end)

-- ЗАЩИТА
addToggle(protPage, "AntiRagdoll (R)", function(state)
    Config.AntiRagdoll = state
    if state then applyAntiRagdollOnce() end
end)
addToggle(protPage, "AntiTouch (T)", function(state)
    Config.AntiTouch = state
end)
make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    Text = "T — проходишь сквозь игроков, бомбы и липучки не цепляются. Ходьба остаётся обычной.",
    TextColor3 = C.TextDim,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
}, protPage)

-- ФИШКИ
addToggle(funPage, "Spin (волчок)", function(state)
    Config.Spin = state
    if state then enableSpin() else disableSpin() end
end)
addSlider(funPage, "SpinSpeed", 5, 100, Config.SpinSpeed, function(v) Config.SpinSpeed = v end)
addToggle(funPage, "Chameleon", function(state)
    Config.Chameleon = state
    if state then enableChameleon() else disableChameleon() end
end)
addToggle(funPage, "Rainbow Trail", function(state)
    Config.Rainbow = state
    if state then enableTrail() else disableTrail() end
end)

-- ТЕЛЕПОРТ
tpList = tpPage
addButton(tpPage, "Обновить список игроков", function()
    refreshPlayers()
end)
refreshPlayers()

-- КРЕДИТЫ
local credCard = make("Frame", {
    Size = UDim2.new(1, 0, 0, 130),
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

make("TextLabel", {
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 96),
    Size = UDim2.new(1, -28, 0, 22),
    Text = "Скрипт для личного использования :)",
    TextColor3 = C.TextDim,
    TextSize = 12,
    Font = Enum.Font.Gotham,
    TextXAlignment = Enum.TextXAlignment.Left,
}, credCard)

task.delay(0.25, function()
    switchTab("Движение")
end)

openWindow()

-- ===== ЦИКЛ =====
local heartbeatConn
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
    elseif input.KeyCode == Enum.KeyCode.RightControl then
        if Window.Visible then
            shrinkWindow(0.25, function()
                Window.Visible = false
            end)
        else
            Window.Visible = true
            openWindow()
        end
    end
end)

-- ===== ПОЛНОЕ ЗАКРЫТИЕ =====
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
    Config.Speed = 16
    Config.JumpPower = 50

    disableFly()
    disableSpin()
    disableTrail()
    disableChameleon()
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
    end)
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
    if Config.Chameleon then enableChameleon() end
    -- сброс кэша чужих частей: у всех игроков уже другие персонажи
    otherPartsCache = {}
end)

print("[МЕНЮ] ГОТОВО v13 — G=Fly, N=Noclip, R=AntiRagdoll, T=AntiTouch, RightControl=свернуть")
