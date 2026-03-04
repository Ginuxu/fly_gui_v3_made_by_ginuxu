-- FLY GUI V3 - PRO EDITION (STATIONARY + SPEED CONTROLS)
local player = game:GetService("Players").LocalPlayer
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")
local playerGui = player:WaitForChild("PlayerGui")

-- Variables de estado
local flying = false
local speed = 60
local bv, bg

--- 1. CREACIÓN DE LA INTERFAZ MEJORADA ---
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FlyV3_Ultimate"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 160, 0, 130)
frame.Position = UDim2.new(0, 20, 0.5, -65)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
frame.BorderSizePixel = 0
frame.Parent = screenGui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Text = "FLY V3 CONTROLS"
title.Size = UDim2.new(1, 0, 0, 30)
title.TextColor3 = Color3.fromRGB(200, 200, 200)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 12
title.Parent = frame

local flyBtn = Instance.new("TextButton")
flyBtn.Name = "Toggle"
flyBtn.Size = UDim2.new(0.9, 0, 0, 35)
flyBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
flyBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
flyBtn.Text = "FLY: OFF"
flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
flyBtn.Font = Enum.Font.GothamBold
flyBtn.Parent = frame
Instance.new("UICorner", flyBtn)

local speedLabel = Instance.new("TextLabel")
speedLabel.Text = "Velocidad: " .. speed
speedLabel.Size = UDim2.new(1, 0, 0, 25)
speedLabel.Position = UDim2.new(0, 0, 0.55, 0)
speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
speedLabel.BackgroundTransparency = 1
speedLabel.Font = Enum.Font.Gotham
speedLabel.Parent = frame

local speedUp = Instance.new("TextButton")
speedUp.Text = "+"
speedUp.Size = UDim2.new(0.4, 0, 0, 25)
speedUp.Position = UDim2.new(0.55, 0, 0.75, 0)
speedUp.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
speedUp.TextColor3 = Color3.fromRGB(255, 255, 255)
speedUp.Parent = frame
Instance.new("UICorner", speedUp)

local speedDown = Instance.new("TextButton")
speedDown.Text = "-"
speedDown.Size = UDim2.new(0.4, 0, 0, 25)
speedDown.Position = UDim2.new(0.05, 0, 0.75, 0)
speedDown.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
speedDown.TextColor3 = Color3.fromRGB(255, 255, 255)
speedDown.Parent = frame
Instance.new("UICorner", speedDown)

--- 2. LÓGICA DE MOVIMIENTO ---

local function getDirection()
	local direction = Vector3.new(0, 0, 0)
	if userInputService:IsKeyDown(Enum.KeyCode.W) then direction += workspace.CurrentCamera.CFrame.LookVector end
	if userInputService:IsKeyDown(Enum.KeyCode.S) then direction -= workspace.CurrentCamera.CFrame.LookVector end
	if userInputService:IsKeyDown(Enum.KeyCode.A) then direction -= workspace.CurrentCamera.CFrame.RightVector end
	if userInputService:IsKeyDown(Enum.KeyCode.D) then direction += workspace.CurrentCamera.CFrame.RightVector end
	return direction
end

local function toggleFly()
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end

	flying = not flying

	if flying then
		flyBtn.Text = "FLY: ON"
		flyBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
		hum.PlatformStand = true

		bg = Instance.new("BodyGyro", root)
		bg.P = 9e4
		bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)

		bv = Instance.new("BodyVelocity", root)
		bv.maxForce = Vector3.new(9e9, 9e9, 9e9)
		bv.velocity = Vector3.new(0, 0, 0)

		task.spawn(function()
			while flying and root and root.Parent do
				local dir = getDirection()
				bv.velocity = dir * speed
				bg.cframe = workspace.CurrentCamera.CFrame
				runService.RenderStepped:Wait()
			end
			if bg then bg:Destroy() end
			if bv then bv:Destroy() end
			hum.PlatformStand = false
		end)
	else
		flyBtn.Text = "FLY: OFF"
		flyBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	end
end

-- Eventos de botones
flyBtn.MouseButton1Click:Connect(toggleFly)

speedUp.MouseButton1Click:Connect(function()
	speed = math.clamp(speed + 20, 10, 500)
	speedLabel.Text = "Velocidad: " .. speed
end)

speedDown.MouseButton1Click:Connect(function()
	speed = math.clamp(speed - 20, 10, 500)
	speedLabel.Text = "Velocidad: " .. speed
end)

-- Tecla F para activar rápido
userInputService.InputBegan:Connect(function(input, gpe)
	if not gpe and input.KeyCode == Enum.KeyCode.F then toggleFly() end
end)
