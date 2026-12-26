-- МЕНЮ ДЛЯ RAGDOLL ENGINE (Xeno) | свернуть: RightControl | закрыть: ✕
print("[МЕНЮ] Скрипт запустился")

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- контейнер GUI без yield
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

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "XenoMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = guiParent

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 280, 0, 300)
Frame.Position = UDim2.new(0.5, -140, 0.4, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
Frame.Active = true
Frame.Draggable = true
Frame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = Frame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 36)
TitleBar.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
TitleBar.Parent = Frame

local TBCorner = Instance.new("UICorner")
TBCorner.CornerRadius = UDim.new(0, 10)
TBCorner.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "🧸 RAGDOLL ENGINE"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 16
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -32, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar

local CCorner = Instance.new("UICorner")
CCorner.CornerRadius = UDim.new(0, 6)
CCorner.Parent = CloseBtn

CloseBtn.MouseButton1Click:Connect(function()
	ScreenGui:Destroy()
end)

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -16, 1, -46)
list.Position = UDim2.new(0, 8, 0, 42)
list.BackgroundTransparency = 1
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new(0, 0, 0, 0)
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = Frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = list

local function addToggle(name, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
	btn.TextColor3 = Color3.fromRGB(230, 230, 230)
	btn.TextSize = 14
	btn.Font = Enum.Font.Gotham
	btn.Text = "  " .. name
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.AutoButtonColor = true
	btn.Parent = list
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn
	local state = false
	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.BackgroundColor3 = state and Color3.fromRGB(60, 160, 90) or Color3.fromRGB(40, 40, 55)
		btn.Text = "  " .. name .. (state and "  ✅" or "  ❌")
		if callback then callback(state) end
	end)
	return btn
end

local function addButton(name, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Color3.fromRGB(55, 55, 90)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 14
	btn.Font = Enum.Font.Gotham
	btn.Text = name
	btn.Parent = list
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 6)
	c.Parent = btn
	btn.MouseButton1Click:Connect(function()
		if callback then callback() end
	end)
	return btn
end

-- ===== ФУНКЦИИ =====

-- Анти-рэгдолл: запрещаем Humanoid падать
local antiRagdoll = false
addToggle("Анти-рэгдолл (не падать)", function(state)
	antiRagdoll = state
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, not state)
			hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, not state)
		end)
		if state then hum:ChangeState(Enum.HumanoidStateType.GettingUp) end
	end
end)

RunService.Heartbeat:Connect(function()
	if antiRagdoll then
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			if hum:GetState() == Enum.HumanoidStateType.Ragdoll
				or hum:GetState() == Enum.HumanoidStateType.FallingDown then
				pcall(function()
					hum:ChangeState(Enum.HumanoidStateType.GettingUp)
				end)
			end
		end
	end
end)

-- Супер-прыжок
local superJump = false
addToggle("Супер-прыжок", function(state)
	superJump = state
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			hum.UseJumpPower = true
			hum.JumpPower = state and 120 or 50
		end)
	end
end)

-- Скорость x2
addToggle("Скорость x2", function(state)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = state and 32 or 16 end
end)

-- Fling вперёд: резкий рывок, сносит тех, кто рядом
addButton("Fling вперёд", function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity = root.CFrame.LookVector * 300
	end
end)

-- Вращающийся флинг: раскручиваемся и отшвыриваем всех вокруг
addButton("Fling вращение", function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		task.spawn(function()
			local hum = char:FindFirstChildOfClass("Humanoid")
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Physics) end)
			root.AssemblyAngularVelocity = Vector3.new(0, 99999, 0)
			task.wait(1)
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end)
			root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		end)
	end
end)

-- Убрать флинг/вращение с себя
addButton("Сброс (нормализовать)", function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if root then
		root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
		root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
	end
	if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.GettingUp) end) end
end)

-- свернуть/развернуть
UIS.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.RightControl then
		Frame.Visible = not Frame.Visible
	end
end)

print("[МЕНЮ] ГОТОВО — свернуть: RightControl, закрыть: крестик")
