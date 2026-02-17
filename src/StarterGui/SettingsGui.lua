--[[
    SettingsGui.lua
    Location: StarterGui (as a LocalScript inside a ScreenGui)
    
    Provides a settings panel with toggleable local visual effects:
    Rain, Black & White, Day/Night, Shadows, Fog.
    All effects are client-side only.
    
    This script is opened/closed by FeaturesHubGui � it does not have
    its own toggle button or keybind.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- -------------------------------------------
-- CONFIGURATION
-- -------------------------------------------
local COLORS = {
	bg = Color3.fromRGB(10, 10, 18),
	card = Color3.fromRGB(20, 20, 35),
	accent = Color3.fromRGB(138, 100, 214),
	accentGlow = Color3.fromRGB(170, 130, 255),
	text = Color3.fromRGB(220, 220, 240),
	textDim = Color3.fromRGB(100, 100, 130),
	toggleOff = Color3.fromRGB(50, 50, 65),
	toggleOn = Color3.fromRGB(138, 100, 214),
	knob = Color3.fromRGB(255, 255, 255),
}

local function tween(instance, props, duration)
	TweenService:Create(instance, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

-- -------------------------------------------
-- SCREEN GUI
-- -------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SettingsGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 8
screenGui.Parent = playerGui

-- Settings panel (centered, hidden by default)
local panel = Instance.new("Frame")
panel.Name = "SettingsPanel"
panel.Size = UDim2.new(0, 320, 0, 380)
panel.Position = UDim2.new(0.5, 0, 0.5, 0)
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.BackgroundColor3 = COLORS.bg
panel.BackgroundTransparency = 0.05
panel.ClipsDescendants = true
panel.Visible = false
panel.Parent = screenGui

local panelCorner = Instance.new("UICorner")
panelCorner.CornerRadius = UDim.new(0, 16)
panelCorner.Parent = panel

local panelStroke = Instance.new("UIStroke")
panelStroke.Color = Color3.fromRGB(255, 255, 255)
panelStroke.Transparency = 0.88
panelStroke.Thickness = 1
panelStroke.Parent = panel

local panelGrad = Instance.new("UIGradient")
panelGrad.Rotation = 160
panelGrad.Color = ColorSequence.new(Color3.fromRGB(10, 10, 18), Color3.fromRGB(18, 14, 28))
panelGrad.Parent = panel

-- Header
local headerLabel = Instance.new("TextLabel")
headerLabel.Size = UDim2.new(1, -32, 0, 22)
headerLabel.Position = UDim2.new(0, 20, 0, 18)
headerLabel.BackgroundTransparency = 1
headerLabel.Text = "SETTINGS"
headerLabel.TextColor3 = COLORS.accent
headerLabel.TextSize = 15
headerLabel.Font = Enum.Font.GothamBold
headerLabel.TextXAlignment = Enum.TextXAlignment.Left
headerLabel.Parent = panel

local subtitleLabel = Instance.new("TextLabel")
subtitleLabel.Size = UDim2.new(1, -32, 0, 14)
subtitleLabel.Position = UDim2.new(0, 20, 0, 42)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Text = "Local visual effects (only you can see)"
subtitleLabel.TextColor3 = COLORS.textDim
subtitleLabel.TextSize = 10
subtitleLabel.Font = Enum.Font.Gotham
subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
subtitleLabel.Parent = panel

local separator = Instance.new("Frame")
separator.Size = UDim2.new(1, -40, 0, 1)
separator.Position = UDim2.new(0, 20, 0, 64)
separator.BackgroundColor3 = COLORS.accent
separator.BackgroundTransparency = 0.6
separator.BorderSizePixel = 0
separator.Parent = panel

-- Close button (drawn X)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "Close"
closeBtn.Size = UDim2.new(0, 28, 0, 28)
closeBtn.Position = UDim2.new(1, -14, 0, 14)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.BackgroundColor3 = COLORS.card
closeBtn.Text = ""
closeBtn.Parent = panel
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

local xLine1 = Instance.new("Frame")
xLine1.Size = UDim2.new(0, 12, 0, 2)
xLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
xLine1.AnchorPoint = Vector2.new(0.5, 0.5)
xLine1.BackgroundColor3 = COLORS.textDim
xLine1.Rotation = 45
xLine1.BorderSizePixel = 0
xLine1.Parent = closeBtn

local xLine2 = Instance.new("Frame")
xLine2.Size = UDim2.new(0, 12, 0, 2)
xLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
xLine2.AnchorPoint = Vector2.new(0.5, 0.5)
xLine2.BackgroundColor3 = COLORS.textDim
xLine2.Rotation = -45
xLine2.BorderSizePixel = 0
xLine2.Parent = closeBtn

-- -------------------------------------------
-- TOGGLE SWITCH CREATOR
-- -------------------------------------------
local settingsState = {}
local TOGGLE_Y_START = 80
local toggleIndex = 0

local function createToggleRow(labelText, settingKey, description, initialValue)
	local yPos = TOGGLE_Y_START + toggleIndex * 56
	toggleIndex += 1
	settingsState[settingKey] = initialValue or false

	-- Row container
	local row = Instance.new("Frame")
	row.Name = settingKey
	row.Size = UDim2.new(1, -32, 0, 48)
	row.Position = UDim2.new(0, 16, 0, yPos)
	row.BackgroundColor3 = COLORS.card
	row.BackgroundTransparency = 0.3
	row.Parent = panel
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 10)

	-- Label
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 180, 0, 18)
	label.Position = UDim2.new(0, 14, 0, 8)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.TextColor3 = COLORS.text
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	-- Description
	local desc = Instance.new("TextLabel")
	desc.Size = UDim2.new(0, 180, 0, 12)
	desc.Position = UDim2.new(0, 14, 0, 28)
	desc.BackgroundTransparency = 1
	desc.Text = description or ""
	desc.TextColor3 = COLORS.textDim
	desc.TextSize = 9
	desc.Font = Enum.Font.Gotham
	desc.TextXAlignment = Enum.TextXAlignment.Left
	desc.Parent = row

	-- Toggle track
	local toggleTrack = Instance.new("Frame")
	toggleTrack.Name = "Track"
	toggleTrack.Size = UDim2.new(0, 44, 0, 24)
	toggleTrack.Position = UDim2.new(1, -14, 0.5, 0)
	toggleTrack.AnchorPoint = Vector2.new(1, 0.5)
	toggleTrack.BackgroundColor3 = settingsState[settingKey] and COLORS.toggleOn or COLORS.toggleOff
	toggleTrack.Parent = row
	Instance.new("UICorner", toggleTrack).CornerRadius = UDim.new(1, 0)

	-- Toggle knob
	local knob = Instance.new("Frame")
	knob.Name = "Knob"
	knob.Size = UDim2.new(0, 20, 0, 20)
	knob.Position = settingsState[settingKey] and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.BackgroundColor3 = COLORS.knob
	knob.Parent = toggleTrack
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	-- Click area
	local clickBtn = Instance.new("TextButton")
	clickBtn.Size = UDim2.new(1, 0, 1, 0)
	clickBtn.BackgroundTransparency = 1
	clickBtn.Text = ""
	clickBtn.Parent = row

	clickBtn.MouseButton1Click:Connect(function()
		settingsState[settingKey] = not settingsState[settingKey]
		local isOn = settingsState[settingKey]

		if settingKey == "rain" then
			print("[SettingsGui] Rain toggle clicked! New state:", isOn)
		end

		if isOn then
			tween(toggleTrack, { BackgroundColor3 = COLORS.toggleOn }, 0.2)
			tween(knob, { Position = UDim2.new(1, -22, 0.5, 0) }, 0.2)
		else
			tween(toggleTrack, { BackgroundColor3 = COLORS.toggleOff }, 0.2)
			tween(knob, { Position = UDim2.new(0, 2, 0.5, 0) }, 0.2)
		end
	end)

	-- Hover
	clickBtn.MouseEnter:Connect(function()
		tween(row, { BackgroundTransparency = 0.1 }, 0.15)
	end)
	clickBtn.MouseLeave:Connect(function()
		tween(row, { BackgroundTransparency = 0.3 }, 0.15)
	end)

	return settingKey
end

-- -------------------------------------------
-- EFFECT IMPLEMENTATIONS & STORAGE
-- -------------------------------------------

-- Store original lighting values
local originalClockTime = Lighting.ClockTime
local originalGlobalShadows = Lighting.GlobalShadows
local originalFogEnd = Lighting.FogEnd
local originalFogStart = Lighting.FogStart
local originalFogColor = Lighting.FogColor

-- Color Correction for B&W
local colorCorrection = Instance.new("ColorCorrectionEffect")
colorCorrection.Name = "SettingsBW"
colorCorrection.Saturation = 0
colorCorrection.Enabled = false
colorCorrection.Parent = Lighting

-- -------------------------------------------
-- CREATE SETTINGS TOGGLES
-- -------------------------------------------
createToggleRow("Rain", "rain", "Gentle rain effect around you", false)
createToggleRow("Black & White", "blackAndWhite", "Desaturate all colors", false)
createToggleRow("Night Mode", "nightMode", "Switch to nighttime", false)
createToggleRow("Shadows", "shadows", "Toggle global shadows", originalGlobalShadows)
createToggleRow("Fog", "fog", "Add atmospheric fog", false)

-- Atmosphere for fog
local fogAtmosphere = Instance.new("Atmosphere")
fogAtmosphere.Name = "SettingsFog"
fogAtmosphere.Density = 0.5
fogAtmosphere.Offset = 0.25
fogAtmosphere.Color = Color3.fromRGB(180, 180, 200)
fogAtmosphere.Decay = Color3.fromRGB(150, 150, 170)
fogAtmosphere.Glare = 0
fogAtmosphere.Haze = 8
fogAtmosphere.Parent = nil -- Not parented until enabled

-- Rain particle system
local rainPart = Instance.new("Part")
rainPart.Name = "SettingsRainEmitter"
rainPart.Anchored = true
rainPart.CanCollide = false
rainPart.Transparency = 1
rainPart.Size = Vector3.new(200, 1, 200)
rainPart.Parent = nil -- Not parented until enabled

local rainEmitter = Instance.new("ParticleEmitter")
rainEmitter.Name = "Rain"
rainEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
rainEmitter.Rate = 400
rainEmitter.Lifetime = NumberRange.new(2, 3)
rainEmitter.Speed = NumberRange.new(250, 350) -- Very high speed for line streaks
rainEmitter.Acceleration = Vector3.new(0, -100, 0) -- Strong gravity
rainEmitter.EmissionDirection = Enum.NormalId.Bottom
rainEmitter.Drag = 0
rainEmitter.SpreadAngle = Vector2.new(3, 3)
rainEmitter.Rotation = NumberRange.new(0, 0)
rainEmitter.RotSpeed = NumberRange.new(0, 0)
rainEmitter.VelocityInheritance = 0
-- THIN LINES - stretched by high velocity along motion direction
rainEmitter.Size = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.05),  -- Very thin width
	NumberSequenceKeypoint.new(0.5, 0.06),
	NumberSequenceKeypoint.new(1, 0.04),
})
rainEmitter.Orientation = Enum.ParticleOrientation.VelocityParallel -- Stretch along motion
rainEmitter.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.1),
	NumberSequenceKeypoint.new(0.5, 0.25),
	NumberSequenceKeypoint.new(1, 0.9),
})
rainEmitter.Color = ColorSequence.new(Color3.fromRGB(100, 180, 255))
rainEmitter.Parent = rainPart

print("[SettingsGui] Rain emitter created with properties:")
print("  - Rate:", rainEmitter.Rate)
print("  - Speed:", rainEmitter.Speed, "(HIGH for line stretching)")
print("  - Size:", rainEmitter.Size, "(THIN: 0.05-0.06 width)")
print("  - Lifetime:", rainEmitter.Lifetime)
print("  - Acceleration:", rainEmitter.Acceleration)
print("  - EmissionDirection:", rainEmitter.EmissionDirection)
print("  - Orientation:", rainEmitter.Orientation, "(VelocityParallel for line effect)")
print("  - Texture:", rainEmitter.Texture)
print("  - Parent:", rainEmitter.Parent and rainEmitter.Parent.Name or "nil")

-- -------------------------------------------
-- APPLY EFFECTS EACH FRAME
-- -------------------------------------------
local rainFrameCount = 0
RunService.RenderStepped:Connect(function()
	local camera = workspace.CurrentCamera

	-- Rain: position emitter above camera
	if settingsState.rain then
		if not rainPart.Parent then
			rainPart.Parent = workspace
			print("[SettingsGui] ===== RAIN TOGGLED ON =====")
			print("[SettingsGui] rainPart parented to workspace")
			print("[SettingsGui] rainPart position:", rainPart.Position)
			print("[SettingsGui] rainPart size:", rainPart.Size)
			print("[SettingsGui] rainEmitter enabled:", rainEmitter.Enabled)
			print("[SettingsGui] rainEmitter rate:", rainEmitter.Rate)
			print("[SettingsGui] rainEmitter parent:", rainEmitter.Parent and rainEmitter.Parent.Name or "nil")
			print("[SettingsGui] rainEmitter ancestor of workspace:", workspace:IsAncestorOf(rainEmitter))
		end
		if camera then
			rainPart.CFrame = CFrame.new(camera.CFrame.Position + Vector3.new(0, 40, 0))
		end
		
		-- Log particle info every 60 frames
		rainFrameCount = rainFrameCount + 1
		if rainFrameCount % 60 == 0 then
			print("[SettingsGui] RAIN FRAME", rainFrameCount, "- Emitter still active and enabled:", rainEmitter.Enabled)
		end
	else
		if rainPart.Parent then
			print("[SettingsGui] ===== RAIN TOGGLED OFF =====")
			print("[SettingsGui] Removing rain emitter from workspace")
			rainPart.Parent = nil
			print("[SettingsGui] Rain emitter removed, Parent is now:", rainPart.Parent)
			rainFrameCount = 0
		end
	end

	-- Black & White
	colorCorrection.Enabled = settingsState.blackAndWhite
	colorCorrection.Saturation = settingsState.blackAndWhite and -1 or 0

	-- Night mode
	if settingsState.nightMode then
		Lighting.ClockTime = 0 -- Midnight
	else
		-- Only restore if we were the ones who changed it
		if Lighting.ClockTime == 0 then
			Lighting.ClockTime = originalClockTime
		end
	end

	-- Shadows
	Lighting.GlobalShadows = settingsState.shadows

	-- Fog
	if settingsState.fog then
		if not fogAtmosphere.Parent then
			fogAtmosphere.Parent = Lighting
		end
	else
		if fogAtmosphere.Parent then
			fogAtmosphere.Parent = nil
		end
	end
end)

-- -------------------------------------------
-- OPEN / CLOSE
-- -------------------------------------------
local isSettingsOpen = false

local function openSettings()
	if isSettingsOpen then return end
	isSettingsOpen = true
	panel.Visible = true
	panel.BackgroundTransparency = 1
	panel.Size = UDim2.new(0, 320, 0, 10)
	tween(panel, {
		Size = UDim2.new(0, 320, 0, 380),
		BackgroundTransparency = 0.05,
	}, 0.25)
end

local function closeSettings()
	if not isSettingsOpen then return end
	isSettingsOpen = false
	tween(panel, {
		Size = UDim2.new(0, 320, 0, 10),
		BackgroundTransparency = 1,
	}, 0.2)
	task.delay(0.22, function()
		if not isSettingsOpen then
			panel.Visible = false
		end
	end)
end

closeBtn.MouseButton1Click:Connect(closeSettings)
closeBtn.MouseEnter:Connect(function()
	tween(closeBtn, { BackgroundColor3 = Color3.fromRGB(180, 50, 50) })
end)
closeBtn.MouseLeave:Connect(function()
	tween(closeBtn, { BackgroundColor3 = COLORS.card })
end)

-- -------------------------------------------
-- PUBLIC API (via _G globals for FeaturesHubGui)
-- -------------------------------------------
_G.OpenSettingsPanel = openSettings
_G.CloseSettingsPanel = closeSettings

print("[SettingsGui] Settings panel initialized.")
print("[SettingsGui] rainPart object created:", rainPart and rainPart.Name or "nil")
print("[SettingsGui] rainEmitter object created:", rainEmitter and rainEmitter.Name or "nil")
print("[SettingsGui] rainPart parent:", rainPart.Parent and rainPart.Parent.Name or "nil")
print("[SettingsGui] rainPart size:", rainPart.Size)
print("[SettingsGui] Initial rain state:", settingsState.rain)
