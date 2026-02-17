    SETTINGS SERVER - Script
    Place in: ServerScriptService
    
    Handles all setting changes: Lighting, Rain, Wind, Fog, Music, Player Collision.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

-- Create RemoteEvent FIRST (before any code that might fail)
local SettingsEvent = ReplicatedStorage:FindFirstChild("SettingsEvent")
if not SettingsEvent then
	SettingsEvent = Instance.new("RemoteEvent")
	SettingsEvent.Name = "SettingsEvent"
	SettingsEvent.Parent = ReplicatedStorage
end

-- Create folder for weather effects
local effectsFolder = Workspace:FindFirstChild("SettingsEffects")
if not effectsFolder then
	effectsFolder = Instance.new("Folder")
	effectsFolder.Name = "SettingsEffects"
	effectsFolder.Parent = Workspace
end

-- Store current settings (for new players joining)
local CurrentSettings = {}
local rainPart = nil
local windInstance = nil

-- Player Collision: CollisionGroupService exists in newer Roblox. Use pcall for compatibility.
local CollisionGroupService
local success, service = pcall(function()
	return game:GetService("CollisionGroupService")
end)
CollisionGroupService = success and service or nil

local function setupCollisionGroups()
	if not CollisionGroupService then return end
	pcall(function()
		CollisionGroupService:RegisterCollisionGroup("PlayersNormal")
		CollisionGroupService:RegisterCollisionGroup("PlayersNoCollide")
		CollisionGroupService:SetCollisionGroupPairState("PlayersNormal", "PlayersNormal", Enum.CollisionGroupState.Default)
		CollisionGroupService:SetCollisionGroupPairState("PlayersNoCollide", "PlayersNoCollide", Enum.CollisionGroupState.Invisible)
	end)
end
setupCollisionGroups()

local function setPlayerCollision(player, enabled)
	if not CollisionGroupService then return end
	local character = player.Character
	if not character then return end
	for _, part in pairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CollisionGroup = enabled and "PlayersNormal" or "PlayersNoCollide"
		end
	end
end

local function applyCollisionToAll(enabled)
	if not CollisionGroupService then return end
	for _, p in pairs(Players:GetPlayers()) do
		setPlayerCollision(p, enabled)
	end
end

if CollisionGroupService then
	Players.PlayerAdded:Connect(function(player)
		player.CharacterAdded:Connect(function()
			if CurrentSettings["PlayerCollision"] == false then
				setPlayerCollision(player, false)
			end
		end)
	end)
	for _, player in pairs(Players:GetPlayers()) do
		player.CharacterAdded:Connect(function()
			if CurrentSettings["PlayerCollision"] == false then
				setPlayerCollision(player, false)
			end
		end)
		if player.Character and CurrentSettings["PlayerCollision"] == false then
			setPlayerCollision(player, false)
		end
	end
end

-- Create rain effect (compatible with older Roblox - no Direction/SpreadAngle)
local RainSupported = true
local function createRain()
	if rainPart then return end
	if not RainSupported then return end
	local ok, result = pcall(function()
		local part = Instance.new("Part")
		part.Name = "RainEffect"
		part.Size = Vector3.new(2000, 1, 2000)
		part.Position = Vector3.new(0, 200, 0)
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.CFrame = CFrame.Angles(math.rad(180), 0, 0)
		part.Parent = effectsFolder

		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "Rain"
		emitter.Rate = 600
		emitter.Lifetime = NumberRange.new(2.5, 3.5)
		emitter.Speed = NumberRange.new(250, 350) -- High speed for line stretching
		emitter.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.05), -- Very thin width for lines
			NumberSequenceKeypoint.new(0.5, 0.06),
			NumberSequenceKeypoint.new(1, 0.04),
		})
		emitter.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.5, 0.25),
			NumberSequenceKeypoint.new(1, 0.9)
		})
		emitter.LightEmission = 0
		emitter.Color = ColorSequence.new(Color3.fromRGB(100, 180, 255)) -- Blue rain lines
		pcall(function() emitter.Acceleration = Vector3.new(0, -100, 0) end) -- Strong gravity
		pcall(function() emitter.Orientation = Enum.ParticleOrientation.VelocityParallel end) -- Stretch along motion for line effect
		pcall(function() emitter.EmissionDirection = Enum.NormalId.Bottom end)
		pcall(function() emitter.SpreadAngle = Vector2.new(3, 3) end)
		emitter.Parent = part
		return part
	end)
	if ok and result then
		rainPart = result
	else
		RainSupported = false
	end
end

local function removeRain()
	if rainPart then
		rainPart:Destroy()
		rainPart = nil
	end
end

-- Create wind effect (Wind may not exist in older Roblox - use pcall)
local WindSupported = true
local function createWind()
	if windInstance then return end
	if not WindSupported then return end
	local ok, wind = pcall(function()
		local w = Instance.new("Wind")
		w.Name = "WindEffect"
		w.Ambient = Vector3.new(0.5, 0, 0.5)
		w.Blow = Vector3.new(0.5, 0, 0.5)
		w.Parent = effectsFolder
		return w
	end)
	if ok and wind then
		windInstance = wind
	else
		WindSupported = false
	end
end

local function removeWind()
	if windInstance then
		windInstance:Destroy()
		windInstance = nil
	end
end

-- Get or create ColorCorrection for black & white
local function getColorCorrection()
	local cc = Lighting:FindFirstChild("SettingsColorCorrection")
	if not cc then
		cc = Instance.new("ColorCorrectionEffect")
		cc.Name = "SettingsColorCorrection"
		cc.Parent = Lighting
	end
	return cc
end

-- Get or create Music (use empty SoundId to avoid 404 - user sets real ID in SoundService)
local function getMusic()
	local music = SoundService:FindFirstChild("SettingsMusic")
	if not music then
		music = Instance.new("Sound")
		music.Name = "SettingsMusic"
		music.Volume = 0.5
		music.Looped = true
		music.SoundId = ""
		music.Parent = SoundService
	end
	return music
end

-- Apply a single setting
local function applySetting(name, value)
	CurrentSettings[name] = value

	if name == "Shadows" then
		Lighting.GlobalShadows = value

	elseif name == "DayNight" then
		Lighting.ClockTime = value and 14 or 0

	elseif name == "BlackWhite" then
		local cc = getColorCorrection()
		cc.Enabled = value
		cc.Saturation = value and -1 or 0

	elseif name == "Rain" then
		if RainSupported and value then createRain() else removeRain() end

	elseif name == "Wind" then
		if WindSupported and value then createWind() else removeWind() end

	elseif name == "Fog" then
		if value then
			Lighting.FogEnd = 150
			Lighting.FogStart = 0
		else
			Lighting.FogEnd = 100000
			Lighting.FogStart = 100000
		end

	elseif name == "Music" then
		local music = getMusic()
		if value then
			if music.SoundId and music.SoundId ~= "" and music.SoundId ~= "rbxassetid://0" then
				music:Play()
			end
		else
			music:Stop()
		end

	elseif name == "PlayerCollision" then
		applyCollisionToAll(value)
	end
end

-- Receive settings from client
SettingsEvent.OnServerEvent:Connect(function(player, settingName, value)
	if type(settingName) ~= "string" or type(value) ~= "boolean" then return end
	local validSettings = {
		Shadows = true, DayNight = true, BlackWhite = true,
		Rain = true, Wind = true, Fog = true,
		Music = true, PlayerCollision = true
	}
	if validSettings[settingName] then
		applySetting(settingName, value)
	end
end)

-- Send current settings to client when they request
local SettingsValuesEvent = ReplicatedStorage:FindFirstChild("SettingsValuesEvent")
if not SettingsValuesEvent then
	SettingsValuesEvent = Instance.new("RemoteFunction")
	SettingsValuesEvent.Name = "SettingsValuesEvent"
	SettingsValuesEvent.Parent = ReplicatedStorage
end
SettingsValuesEvent.OnServerInvoke = function(player)
	return CurrentSettings
end

-- Default settings
local defaults = {
	Shadows = true,
	DayNight = true,
	BlackWhite = false,
	Rain = true,
	Wind = true,
	Fog = false,
	Music = false,
	PlayerCollision = true
}
for k, v in pairs(defaults) do
	if CurrentSettings[k] == nil then
		applySetting(k, v)
	end
end
