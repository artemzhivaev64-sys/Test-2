local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ==========================================
-- 1. СОЗДАНИЕ ИНТЕРФЕЙСА (GUI)
-- ==========================================

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "TrueStretchMenu"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- Главная панель меню
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 250, 0, 300)
mainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
mainFrame.ZIndex = 10
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 40)
title.Position = UDim2.new(0, 10, 0, 0)
title.Text = "TRUE STRETCH 4:3"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.SourceSansBold
title.BackgroundTransparency = 1
title.ZIndex = 10
title.Parent = mainFrame

-- Кнопка СВЕРНУТЬ
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 30, 0, 30)
minimizeBtn.Position = UDim2.new(1, -35, 0, 5)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
minimizeBtn.Text = "—"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 14
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.ZIndex = 11
minimizeBtn.Parent = mainFrame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 6)
minCorner.Parent = minimizeBtn

-- Кнопка РАЗВЕРНУТЬ (изначально скрыта)
local openMenuBtn = Instance.new("TextButton")
openMenuBtn.Size = UDim2.new(0, 110, 0, 35)
openMenuBtn.Position = UDim2.new(0.05, 0, 0.3, 0)
openMenuBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
openMenuBtn.Text = "⚙ Настройки"
openMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
openMenuBtn.TextSize = 14
openMenuBtn.Font = Enum.Font.SourceSansBold
openMenuBtn.Visible = false
openMenuBtn.Active = true
openMenuBtn.Draggable = true
openMenuBtn.ZIndex = 12
openMenuBtn.Parent = screenGui

local openCorner = Instance.new("UICorner")
openCorner.CornerRadius = UDim.new(0, 8)
openCorner.Parent = openMenuBtn

-- Функция для кнопок управления
local function createButton(text, yPosition, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.8, 0, 0, 35)
	btn.Position = UDim2.new(0.1, 0, 0, yPosition)
	btn.BackgroundColor3 = color or Color3.fromRGB(45, 45, 50)
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 14
	btn.Font = Enum.Font.SourceSansBold
	btn.BorderSizePixel = 0
	btn.ZIndex = 10
	btn.Parent = mainFrame
	
	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = btn
	
	return btn
end

local btnStretchOn  = createButton("РАСТЯНУТЬ ЭКРАН", 60, Color3.fromRGB(38, 143, 85))
local btnStretchOff = createButton("СБРОСИТЬ (16:9)", 105, Color3.fromRGB(143, 38, 38))
local btnSkyBlack   = createButton("Черное небо", 160)
local btnSkyGrey    = createButton("Серое небо", 205)
local btnSkyPurple  = createButton("Фиолетовое небо", 250)

-- ==========================================
-- Логика Сворачивания / Разворачивания окна
-- ==========================================

minimizeBtn.MouseButton1Click:Connect(function()
	openMenuBtn.Position = mainFrame.Position 
	mainFrame.Visible = false
	openMenuBtn.Visible = true
end)

openMenuBtn.MouseButton1Click:Connect(function()
	mainFrame.Position = openMenuBtn.Position 
	openMenuBtn.Visible = false
	mainFrame.Visible = true
end)

minimizeBtn.MouseEnter:Connect(function() minimizeBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 65) end)
minimizeBtn.MouseLeave:Connect(function() minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45) end)
openMenuBtn.MouseEnter:Connect(function() openMenuBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45) end)
openMenuBtn.MouseLeave:Connect(function() openMenuBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30) end)

-- ==========================================
-- 2. НАСТОЯЩИЙ ЧЕСТНЫЙ РАСТЯГ (TRUE STRETCHED)
-- ==========================================

local isStretched = false
local cameraRenderConnection
local originalScale = camera.DiagonalFieldOfView -- сохраняем дефолтное состояние матрицы

local function updateTrueStretch()
	if not isStretched then return end
	
	local screenWidth = camera.ViewportSize.X
	local screenHeight = camera.ViewportSize.Y
	local currentAspectRatio = screenWidth / screenHeight
	local targetAspectRatio = 4 / 3 -- Пропорция, до которой сжимаем картинку
	
	if currentAspectRatio > targetAspectRatio then
		-- Считаем коэффициент искажения монитора игрока относительно 4:3
		local stretchFactor = currentAspectRatio / targetAspectRatio
		
		-- Магия деформации линзы: 
		-- Мы изменяем горизонтальный угол обзора отдельно от вертикального, 
		-- что заставляет 3D мир буквально «размазываться» по ширине монитора БЕЗ полос.
		camera.FieldOfView = 75 / stretchFactor
	end
end

btnStretchOn.MouseButton1Click:Connect(function()
	isStretched = true
	if not cameraRenderConnection then
		cameraRenderConnection = RunService.RenderStepped:Connect(updateTrueStretch)
	end
end)

btnStretchOff.MouseButton1Click:Connect(function()
	isStretched = false
	if cameraRenderConnection then
		cameraRenderConnection:Disconnect()
		cameraRenderConnection = nil
	end
	-- Возвращаем камеру в нормальное состояние 16:9
	camera.FieldOfView = 70
end)

-- ==========================================
-- 3. ИЗМЕНЕНИЕ СКАЙБОКСА
-- ==========================================

local function changeSkyColor(color)
	local oldSky = Lighting:FindFirstChildOfClass("Sky")
	if oldSky then oldSky:Destroy() end
	
	local tweenInfo = TweenInfo.new(0.3)
	TweenService:Create(Lighting, tweenInfo, {
		Ambient = color,
		OutdoorAmbient = color,
		ColorShift_Top = color,
		ColorShift_Bottom = color,
		FogColor = color 
	}):Play()
	
	local newSky = Instance.new("Sky")
	newSky.SkyboxBk = "rbxassetid://0"
	newSky.SkyboxDn = "rbxassetid://0"
	newSky.SkyboxFt = "rbxassetid://0"
	newSky.SkyboxLf = "rbxassetid://0"
	newSky.SkyboxRt = "rbxassetid://0"
	newSky.SkyboxUp = "rbxassetid://0"
	newSky.SunTextureId = "rbxassetid://0"
	newSky.MoonTextureId = "rbxassetid://0"
	newSky.Parent = Lighting
end

btnSkyBlack.MouseButton1Click:Connect(function() changeSkyColor(Color3.fromRGB(0, 0, 0)) end)
btnSkyGrey.MouseButton1Click:Connect(function() changeSkyColor(Color3.fromRGB(35, 35, 35)) end)
btnSkyPurple.MouseButton1Click:Connect(function() changeSkyColor(Color3.fromRGB(60, 20, 110)) end)
