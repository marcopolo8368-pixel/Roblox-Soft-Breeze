--[[
    EmoteWheelGui.lua
    Location: StarterGui (as a LocalScript inside a ScreenGui)
    
    Radial emote wheel with custom-drawn icons (no emojis, no text placeholders).
    Icons are built programmatically using Frame shapes for pixel-perfect rendering.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayEmoteEvent = Remotes:WaitForChild("PlayEmote")
local StopEmoteEvent = Remotes:WaitForChild("StopEmote")

-- -------------------------------------------
-- CONFIGURATION
-- -------------------------------------------
local WHEEL_RADIUS = 145
local BUTTON_SIZE = 74
local TOGGLE_KEY = Enum.KeyCode.B
local ANIMATION_TIME = 0.25

local EMOTES = {
	{
		name = "ChillLay",
		label = "Chill Lay",
		color = Color3.fromRGB(138, 100, 214),
		colorDark = Color3.fromRGB(90, 60, 160),
		iconType = "moon",
	},
	{
		name = "Stargazer",
		label = "Stargazer",
		color = Color3.fromRGB(79, 172, 254),
		colorDark = Color3.fromRGB(40, 110, 200),
		iconType = "star",
	},
	{
		name = "Meditate",
		label = "Meditate",
		color = Color3.fromRGB(67, 206, 162),
		colorDark = Color3.fromRGB(30, 150, 110),
		iconType = "lotus",
	},
	{
		name = "Wave",
		label = "Wave",
		color = Color3.fromRGB(252, 203, 82),
		colorDark = Color3.fromRGB(200, 155, 40),
		iconType = "hand",
	},
	{
		name = "Vibe",
		label = "Vibe",
		color = Color3.fromRGB(254, 132, 160),
		colorDark = Color3.fromRGB(200, 80, 110),
		iconType = "music",
	},
	{
		name = "HugReady",
		label = "Hug Ready",
		color = Color3.fromRGB(255, 154, 86),
		colorDark = Color3.fromRGB(200, 110, 50),
		iconType = "heart",
	},
}

-- -------------------------------------------
-- ICON DRAWING FUNCTIONS
-- -------------------------------------------
-- All icons are drawn from Frame elements for perfect rendering

local function createMoonIcon(parent)
	-- Crescent moon: large circle with a dark circle overlapping
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 28, 0, 28)
	container.Position = UDim2.new(0.5, 0, 0.5, -2)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local moon = Instance.new("Frame")
	moon.Size = UDim2.new(0, 22, 0, 22)
	moon.Position = UDim2.new(0, 0, 0, 3)
	moon.BackgroundColor3 = Color3.new(1, 1, 1)
	moon.Parent = container
	local mc = Instance.new("UICorner")
	mc.CornerRadius = UDim.new(1, 0)
	mc.Parent = moon

	-- Dark overlay to create crescent shape
	local cutout = Instance.new("Frame")
	cutout.Size = UDim2.new(0, 18, 0, 18)
	cutout.Position = UDim2.new(0, 8, 0, 0)
	cutout.BackgroundColor3 = parent.BackgroundColor3 -- Match parent bg
	cutout.Parent = container
	cutout.ZIndex = 2
	local cc = Instance.new("UICorner")
	cc.CornerRadius = UDim.new(1, 0)
	cc.Parent = cutout

	-- Small stars
	for _, pos in ipairs({{18, 2, 4}, {24, 10, 3}}) do
		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, pos[3], 0, pos[3])
		dot.Position = UDim2.new(0, pos[1], 0, pos[2])
		dot.BackgroundColor3 = Color3.new(1, 1, 1)
		dot.BackgroundTransparency = 0.3
		dot.Parent = container
		dot.ZIndex = 3
		local dc = Instance.new("UICorner")
		dc.CornerRadius = UDim.new(1, 0)
		dc.Parent = dot
	end
end

local function createStarIcon(parent)
	-- 4-pointed star from two rotated rounded rectangles
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 26, 0, 26)
	container.Position = UDim2.new(0.5, 0, 0.5, -2)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local bar1 = Instance.new("Frame")
	bar1.Size = UDim2.new(0, 8, 0, 24)
	bar1.Position = UDim2.new(0.5, 0, 0.5, 0)
	bar1.AnchorPoint = Vector2.new(0.5, 0.5)
	bar1.BackgroundColor3 = Color3.new(1, 1, 1)
	bar1.Rotation = 0
	bar1.Parent = container
	local c1 = Instance.new("UICorner")
	c1.CornerRadius = UDim.new(0, 4)
	c1.Parent = bar1

	local bar2 = Instance.new("Frame")
	bar2.Size = UDim2.new(0, 8, 0, 24)
	bar2.Position = UDim2.new(0.5, 0, 0.5, 0)
	bar2.AnchorPoint = Vector2.new(0.5, 0.5)
	bar2.BackgroundColor3 = Color3.new(1, 1, 1)
	bar2.Rotation = 90
	bar2.Parent = container
	local c2 = Instance.new("UICorner")
	c2.CornerRadius = UDim.new(0, 4)
	c2.Parent = bar2

	local bar3 = Instance.new("Frame")
	bar3.Size = UDim2.new(0, 6, 0, 18)
	bar3.Position = UDim2.new(0.5, 0, 0.5, 0)
	bar3.AnchorPoint = Vector2.new(0.5, 0.5)
	bar3.BackgroundColor3 = Color3.new(1, 1, 1)
	bar3.BackgroundTransparency = 0.15
	bar3.Rotation = 45
	bar3.Parent = container
	local c3 = Instance.new("UICorner")
	c3.CornerRadius = UDim.new(0, 3)
	c3.Parent = bar3

	local bar4 = Instance.new("Frame")
	bar4.Size = UDim2.new(0, 6, 0, 18)
	bar4.Position = UDim2.new(0.5, 0, 0.5, 0)
	bar4.AnchorPoint = Vector2.new(0.5, 0.5)
	bar4.BackgroundColor3 = Color3.new(1, 1, 1)
	bar4.BackgroundTransparency = 0.15
	bar4.Rotation = -45
	bar4.Parent = container
	local c4 = Instance.new("UICorner")
	c4.CornerRadius = UDim.new(0, 3)
	c4.Parent = bar4

	-- Center glow dot
	local centerDot = Instance.new("Frame")
	centerDot.Size = UDim2.new(0, 10, 0, 10)
	centerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
	centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	centerDot.BackgroundColor3 = Color3.new(1, 1, 1)
	centerDot.ZIndex = 2
	centerDot.Parent = container
	local cd = Instance.new("UICorner")
	cd.CornerRadius = UDim.new(1, 0)
	cd.Parent = centerDot
end

local function createLotusIcon(parent)
	-- Zen/lotus: concentric circles with inner dot
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 28, 0, 28)
	container.Position = UDim2.new(0.5, 0, 0.5, -2)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = parent

	-- Outer ring
	local outerRing = Instance.new("Frame")
	outerRing.Size = UDim2.new(0, 26, 0, 26)
	outerRing.Position = UDim2.new(0.5, 0, 0.5, 0)
	outerRing.AnchorPoint = Vector2.new(0.5, 0.5)
	outerRing.BackgroundTransparency = 1
	outerRing.Parent = container
	local oc = Instance.new("UICorner")
	oc.CornerRadius = UDim.new(1, 0)
	oc.Parent = outerRing
	local os = Instance.new("UIStroke")
	os.Color = Color3.new(1, 1, 1)
	os.Thickness = 2.5
	os.Transparency = 0
	os.Parent = outerRing

	-- Middle ring
	local midRing = Instance.new("Frame")
	midRing.Size = UDim2.new(0, 16, 0, 16)
	midRing.Position = UDim2.new(0.5, 0, 0.5, 0)
	midRing.AnchorPoint = Vector2.new(0.5, 0.5)
	midRing.BackgroundTransparency = 1
	midRing.Parent = container
	local mc = Instance.new("UICorner")
	mc.CornerRadius = UDim.new(1, 0)
	mc.Parent = midRing
	local ms = Instance.new("UIStroke")
	ms.Color = Color3.new(1, 1, 1)
	ms.Thickness = 1.5
	ms.Transparency = 0.2
	ms.Parent = midRing

	-- Center dot
	local centerDot = Instance.new("Frame")
	centerDot.Size = UDim2.new(0, 6, 0, 6)
	centerDot.Position = UDim2.new(0.5, 0, 0.5, 0)
	centerDot.AnchorPoint = Vector2.new(0.5, 0.5)
	centerDot.BackgroundColor3 = Color3.new(1, 1, 1)
	centerDot.Parent = container
	local dc = Instance.new("UICorner")
	dc.CornerRadius = UDim.new(1, 0)
	dc.Parent = centerDot
end

local function createHandIcon(parent)
	-- Waving hand: palm (rounded rect) + 4 fingers (thin rounded rects)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 26, 0, 28)
	container.Position = UDim2.new(0.5, 0, 0.5, -2)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Rotation = -10
	container.Parent = parent

	-- Palm
	local palm = Instance.new("Frame")
	palm.Size = UDim2.new(0, 16, 0, 14)
	palm.Position = UDim2.new(0.5, -1, 1, -3)
	palm.AnchorPoint = Vector2.new(0.5, 1)
	palm.BackgroundColor3 = Color3.new(1, 1, 1)
	palm.Parent = container
	local pc = Instance.new("UICorner")
	pc.CornerRadius = UDim.new(0, 5)
	pc.Parent = palm

	-- Fingers (4 lines fanned out)
	local fingerData = {
		{x = 0, w = 4, h = 15, rot = 10},
		{x = 5, w = 4, h = 17, rot = 3},
		{x = 10, w = 4, h = 16, rot = -3},
		{x = 15, w = 4, h = 13, rot = -10},
	}
	for _, f in ipairs(fingerData) do
		local finger = Instance.new("Frame")
		finger.Size = UDim2.new(0, f.w, 0, f.h)
		finger.Position = UDim2.new(0, f.x + 3, 0, 2)
		finger.BackgroundColor3 = Color3.new(1, 1, 1)
		finger.Rotation = f.rot
		finger.Parent = container
		local fc = Instance.new("UICorner")
		fc.CornerRadius = UDim.new(0, 2)
		fc.Parent = finger
	end

	-- Thumb
	local thumb = Instance.new("Frame")
	thumb.Size = UDim2.new(0, 4, 0, 10)
	thumb.Position = UDim2.new(0, -1, 0, 14)
	thumb.Rotation = 40
	thumb.BackgroundColor3 = Color3.new(1, 1, 1)
	thumb.Parent = container
	local tc = Instance.new("UICorner")
	tc.CornerRadius = UDim.new(0, 2)
	tc.Parent = thumb
end

local function createMusicIcon(parent)
	-- Music note: circle head + stem + flag
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 24, 0, 28)
	container.Position = UDim2.new(0.5, 0, 0.5, -2)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = parent

	-- Note head (bottom)
	local head = Instance.new("Frame")
	head.Size = UDim2.new(0, 10, 0, 8)
	head.Position = UDim2.new(0, 2, 1, -4)
	head.AnchorPoint = Vector2.new(0, 1)
	head.BackgroundColor3 = Color3.new(1, 1, 1)
	head.Rotation = -20
	head.Parent = container
	local hc = Instance.new("UICorner")
	hc.CornerRadius = UDim.new(1, 0)
	hc.Parent = head

	-- Stem
	local stem = Instance.new("Frame")
	stem.Size = UDim2.new(0, 3, 0, 22)
	stem.Position = UDim2.new(0, 10, 0, 2)
	stem.BackgroundColor3 = Color3.new(1, 1, 1)
	stem.Parent = container
	local sc = Instance.new("UICorner")
	sc.CornerRadius = UDim.new(0, 1)
	sc.Parent = stem

	-- Flag
	local flag = Instance.new("Frame")
	flag.Size = UDim2.new(0, 8, 0, 10)
	flag.Position = UDim2.new(0, 13, 0, 2)
	flag.BackgroundColor3 = Color3.new(1, 1, 1)
	flag.BackgroundTransparency = 0.1
	flag.Parent = container
	local fc = Instance.new("UICorner")
	fc.CornerRadius = UDim.new(0, 4)
	fc.Parent = flag

	-- Second note head
	local head2 = Instance.new("Frame")
	head2.Size = UDim2.new(0, 9, 0, 7)
	head2.Position = UDim2.new(0, 14, 1, -1)
	head2.AnchorPoint = Vector2.new(0, 1)
	head2.BackgroundColor3 = Color3.new(1, 1, 1)
	head2.Rotation = -20
	head2.Parent = container
	local hc2 = Instance.new("UICorner")
	hc2.CornerRadius = UDim.new(1, 0)
	hc2.Parent = head2

	-- Second stem
	local stem2 = Instance.new("Frame")
	stem2.Size = UDim2.new(0, 3, 0, 18)
	stem2.Position = UDim2.new(0, 20, 0, 5)
	stem2.BackgroundColor3 = Color3.new(1, 1, 1)
	stem2.Parent = container
	local sc2 = Instance.new("UICorner")
	sc2.CornerRadius = UDim.new(0, 1)
	sc2.Parent = stem2

	-- Beam connecting tops
	local beam = Instance.new("Frame")
	beam.Size = UDim2.new(0, 13, 0, 3)
	beam.Position = UDim2.new(0, 10, 0, 2)
	beam.BackgroundColor3 = Color3.new(1, 1, 1)
	beam.Rotation = 12
	beam.Parent = container
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 1)
	bc.Parent = beam
end

local function createHeartIcon(parent)
	-- Heart: two overlapping circles + rotated square
	local container = Instance.new("Frame")
	container.Size = UDim2.new(0, 26, 0, 24)
	container.Position = UDim2.new(0.5, 0, 0.5, -1)
	container.AnchorPoint = Vector2.new(0.5, 0.5)
	container.BackgroundTransparency = 1
	container.Parent = parent

	-- Left bump
	local leftBump = Instance.new("Frame")
	leftBump.Size = UDim2.new(0, 14, 0, 14)
	leftBump.Position = UDim2.new(0, 2, 0, 0)
	leftBump.BackgroundColor3 = Color3.new(1, 1, 1)
	leftBump.Parent = container
	local lb = Instance.new("UICorner")
	lb.CornerRadius = UDim.new(1, 0)
	lb.Parent = leftBump

	-- Right bump
	local rightBump = Instance.new("Frame")
	rightBump.Size = UDim2.new(0, 14, 0, 14)
	rightBump.Position = UDim2.new(0, 10, 0, 0)
	rightBump.BackgroundColor3 = Color3.new(1, 1, 1)
	rightBump.Parent = container
	local rb = Instance.new("UICorner")
	rb.CornerRadius = UDim.new(1, 0)
	rb.Parent = rightBump

	-- Bottom diamond
	local bottom = Instance.new("Frame")
	bottom.Size = UDim2.new(0, 17, 0, 17)
	bottom.Position = UDim2.new(0.5, 0, 0, 8)
	bottom.AnchorPoint = Vector2.new(0.5, 0)
	bottom.BackgroundColor3 = Color3.new(1, 1, 1)
	bottom.Rotation = 45
	bottom.Parent = container
	local bc = Instance.new("UICorner")
	bc.CornerRadius = UDim.new(0, 2)
	bc.Parent = bottom
end

local iconCreators = {
	moon = createMoonIcon,
	star = createStarIcon,
	lotus = createLotusIcon,
	hand = createHandIcon,
	music = createMusicIcon,
	heart = createHeartIcon,
}

-- -------------------------------------------
-- HELPER: create clean X close button
-- -------------------------------------------
local function createCloseX(parent, size, color)
	local s = size or 12
	local c = color or Color3.new(1, 1, 1)

	local line1 = Instance.new("Frame")
	line1.Size = UDim2.new(0, s, 0, 2)
	line1.Position = UDim2.new(0.5, 0, 0.5, 0)
	line1.AnchorPoint = Vector2.new(0.5, 0.5)
	line1.BackgroundColor3 = c
	line1.Rotation = 45
	line1.BorderSizePixel = 0
	line1.Parent = parent

	local line2 = Instance.new("Frame")
	line2.Size = UDim2.new(0, s, 0, 2)
	line2.Position = UDim2.new(0.5, 0, 0.5, 0)
	line2.AnchorPoint = Vector2.new(0.5, 0.5)
	line2.BackgroundColor3 = c
	line2.Rotation = -45
	line2.BorderSizePixel = 0
	line2.Parent = parent
end

-- -------------------------------------------
-- TWEEN HELPER
-- -------------------------------------------
local function tweenProps(instance, props, duration, easingStyle, easingDirection)
	local tween = TweenService:Create(
		instance,
		TweenInfo.new(duration or ANIMATION_TIME, easingStyle or Enum.EasingStyle.Back, easingDirection or Enum.EasingDirection.Out),
		props
	)
	tween:Play()
	return tween
end

-- -------------------------------------------
-- CREATE SCREEN GUI
-- -------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EmoteWheelGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 5
screenGui.Parent = playerGui

-- Main container
local container = Instance.new("Frame")
container.Name = "WheelContainer"
container.Size = UDim2.new(0, WHEEL_RADIUS * 2 + BUTTON_SIZE + 40, 0, WHEEL_RADIUS * 2 + BUTTON_SIZE + 40)
container.Position = UDim2.new(0.5, 0, 0.5, 0)
container.AnchorPoint = Vector2.new(0.5, 0.5)
container.BackgroundTransparency = 1
container.Visible = false
container.Parent = screenGui

-- Center circle
local centerCircle = Instance.new("Frame")
centerCircle.Name = "CenterBg"
centerCircle.Size = UDim2.new(0, WHEEL_RADIUS * 2 + 60, 0, WHEEL_RADIUS * 2 + 60)
centerCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
centerCircle.AnchorPoint = Vector2.new(0.5, 0.5)
centerCircle.BackgroundColor3 = Color3.fromRGB(10, 10, 18)
centerCircle.BackgroundTransparency = 0.2
centerCircle.Parent = container

local centerCorner = Instance.new("UICorner")
centerCorner.CornerRadius = UDim.new(1, 0)
centerCorner.Parent = centerCircle

local centerStroke = Instance.new("UIStroke")
centerStroke.Color = Color3.fromRGB(255, 255, 255)
centerStroke.Transparency = 0.85
centerStroke.Thickness = 1.5
centerStroke.Parent = centerCircle

local centerGradient = Instance.new("UIGradient")
centerGradient.Rotation = 135
centerGradient.Color = ColorSequence.new(Color3.fromRGB(15, 15, 30), Color3.fromRGB(25, 20, 40))
centerGradient.Parent = centerCircle

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(0, 100, 0, 24)
titleLabel.Position = UDim2.new(0.5, 0, 0.5, -14)
titleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "EMOTES"
titleLabel.TextColor3 = Color3.fromRGB(200, 200, 230)
titleLabel.TextSize = 16
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Parent = centerCircle

-- Hint
local hintLabel = Instance.new("TextLabel")
hintLabel.Size = UDim2.new(0, 120, 0, 16)
hintLabel.Position = UDim2.new(0.5, 0, 0.5, 6)
hintLabel.AnchorPoint = Vector2.new(0.5, 0.5)
hintLabel.BackgroundTransparency = 1
hintLabel.Text = "Press B to close"
hintLabel.TextColor3 = Color3.fromRGB(100, 100, 130)
hintLabel.TextSize = 10
hintLabel.Font = Enum.Font.Gotham
hintLabel.Parent = centerCircle

-- Stop button
local stopButton = Instance.new("TextButton")
stopButton.Name = "StopEmote"
stopButton.Size = UDim2.new(0, 64, 0, 26)
stopButton.Position = UDim2.new(0.5, 0, 0.5, 30)
stopButton.AnchorPoint = Vector2.new(0.5, 0.5)
stopButton.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
stopButton.BackgroundTransparency = 0.2
stopButton.Text = ""
stopButton.Parent = centerCircle

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 8)
stopCorner.Parent = stopButton

local stopStroke = Instance.new("UIStroke")
stopStroke.Color = Color3.fromRGB(255, 100, 100)
stopStroke.Transparency = 0.6
stopStroke.Thickness = 1
stopStroke.Parent = stopButton

-- X icon inside stop button
createCloseX(stopButton, 10, Color3.fromRGB(255, 200, 200))

-- "STOP" label below the X
local stopLabel = Instance.new("TextLabel")
stopLabel.Size = UDim2.new(1, 0, 0, 10)
stopLabel.Position = UDim2.new(0.5, 0, 1, 1)
stopLabel.AnchorPoint = Vector2.new(0.5, 0)
stopLabel.BackgroundTransparency = 1
stopLabel.Text = "STOP"
stopLabel.TextColor3 = Color3.fromRGB(200, 150, 150)
stopLabel.TextSize = 8
stopLabel.Font = Enum.Font.GothamBold
stopLabel.Parent = stopButton

-- -------------------------------------------
-- CREATE EMOTE BUTTONS WITH DRAWN ICONS
-- -------------------------------------------
local emoteButtons = {}
local numEmotes = #EMOTES

for i, emote in ipairs(EMOTES) do
	local angle = (math.pi * 2 / numEmotes) * (i - 1) - math.pi / 2
	local x = math.cos(angle) * WHEEL_RADIUS
	local y = math.sin(angle) * WHEEL_RADIUS

	local btnFrame = Instance.new("Frame")
	btnFrame.Name = "Emote_" .. emote.name
	btnFrame.Size = UDim2.new(0, BUTTON_SIZE, 0, BUTTON_SIZE)
	btnFrame.Position = UDim2.new(0.5, x, 0.5, y)
	btnFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	btnFrame.BackgroundColor3 = emote.color
	btnFrame.BackgroundTransparency = 0.15
	btnFrame.Parent = container

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(1, 0)
	btnCorner.Parent = btnFrame

	local btnGradient = Instance.new("UIGradient")
	btnGradient.Rotation = 135
	btnGradient.Color = ColorSequence.new(emote.color, emote.colorDark)
	btnGradient.Parent = btnFrame

	local btnStroke = Instance.new("UIStroke")
	btnStroke.Color = Color3.fromRGB(255, 255, 255)
	btnStroke.Transparency = 0.7
	btnStroke.Thickness = 1.5
	btnStroke.Parent = btnFrame

	-- Draw the icon
	local creator = iconCreators[emote.iconType]
	if creator then
		creator(btnFrame)
	end

	-- Label below
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "Label"
	nameLabel.Size = UDim2.new(0, 80, 0, 14)
	nameLabel.Position = UDim2.new(0.5, 0, 1, 6)
	nameLabel.AnchorPoint = Vector2.new(0.5, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = emote.label
	nameLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
	nameLabel.TextSize = 10
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = btnFrame

	-- Glow ring
	local glowRing = Instance.new("Frame")
	glowRing.Size = UDim2.new(1, 12, 1, 12)
	glowRing.Position = UDim2.new(0.5, 0, 0.5, 0)
	glowRing.AnchorPoint = Vector2.new(0.5, 0.5)
	glowRing.BackgroundTransparency = 1
	glowRing.Parent = btnFrame
	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(1, 0)
	glowCorner.Parent = glowRing
	local glowStroke = Instance.new("UIStroke")
	glowStroke.Name = "GlowStroke"
	glowStroke.Color = emote.color
	glowStroke.Transparency = 1
	glowStroke.Thickness = 3
	glowStroke.Parent = glowRing

	-- Clickable
	local clickBtn = Instance.new("TextButton")
	clickBtn.Name = "ClickArea"
	clickBtn.Size = UDim2.new(1, 0, 1, 0)
	clickBtn.BackgroundTransparency = 1
	clickBtn.Text = ""
	clickBtn.ZIndex = 10
	clickBtn.Parent = btnFrame

	emoteButtons[i] = {
		frame = btnFrame,
		emote = emote,
		button = clickBtn,
		stroke = btnStroke,
		glowStroke = glowStroke,
		originalPos = UDim2.new(0.5, x, 0.5, y),
	}
end

-- -------------------------------------------
-- ANIMATIONS
-- -------------------------------------------
local isOpen = false
local currentEmote = nil

local function openWheel()
	if isOpen then return end
	isOpen = true
	container.Visible = true

	centerCircle.Size = UDim2.new(0, 20, 0, 20)
	centerCircle.BackgroundTransparency = 1
	tweenProps(centerCircle, {
		Size = UDim2.new(0, WHEEL_RADIUS * 2 + 60, 0, WHEEL_RADIUS * 2 + 60),
		BackgroundTransparency = 0.2,
	}, ANIMATION_TIME, Enum.EasingStyle.Back)

	for i, data in ipairs(emoteButtons) do
		data.frame.Position = UDim2.new(0.5, 0, 0.5, 0)
		data.frame.Size = UDim2.new(0, 0, 0, 0)
		data.frame.BackgroundTransparency = 1

		task.delay(i * 0.04, function()
			tweenProps(data.frame, {
				Position = data.originalPos,
				Size = UDim2.new(0, BUTTON_SIZE, 0, BUTTON_SIZE),
				BackgroundTransparency = 0.15,
			}, ANIMATION_TIME + 0.08, Enum.EasingStyle.Back)
		end)
	end
end

local function closeWheel()
	if not isOpen then return end
	isOpen = false

	for _, data in ipairs(emoteButtons) do
		tweenProps(data.frame, {
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
		}, ANIMATION_TIME * 0.8, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	end

	tweenProps(centerCircle, {
		Size = UDim2.new(0, 20, 0, 20),
		BackgroundTransparency = 1,
	}, ANIMATION_TIME * 0.8, Enum.EasingStyle.Back, Enum.EasingDirection.In)

	task.delay(ANIMATION_TIME + 0.05, function()
		if not isOpen then container.Visible = false end
	end)
end

-- -------------------------------------------
-- INPUT / INTERACTION
-- -------------------------------------------
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == TOGGLE_KEY then
		if isOpen then closeWheel() else openWheel() end
	end
end)

for _, data in ipairs(emoteButtons) do
	data.button.MouseButton1Click:Connect(function()
		tweenProps(data.frame, { Size = UDim2.new(0, BUTTON_SIZE + 12, 0, BUTTON_SIZE + 12) }, 0.08, Enum.EasingStyle.Quad)
		task.delay(0.08, function()
			tweenProps(data.frame, { Size = UDim2.new(0, BUTTON_SIZE, 0, BUTTON_SIZE) }, 0.1, Enum.EasingStyle.Quad)
		end)
		currentEmote = data.emote.name
		PlayEmoteEvent:FireServer(data.emote.name)
		closeWheel()
	end)

	data.button.MouseEnter:Connect(function()
		tweenProps(data.frame, { Size = UDim2.new(0, BUTTON_SIZE + 10, 0, BUTTON_SIZE + 10) }, 0.15, Enum.EasingStyle.Quad)
		tweenProps(data.stroke, { Transparency = 0.3, Thickness = 2 }, 0.15, Enum.EasingStyle.Quad)
		tweenProps(data.glowStroke, { Transparency = 0.4 }, 0.15, Enum.EasingStyle.Quad)
	end)

	data.button.MouseLeave:Connect(function()
		tweenProps(data.frame, { Size = UDim2.new(0, BUTTON_SIZE, 0, BUTTON_SIZE) }, 0.15, Enum.EasingStyle.Quad)
		tweenProps(data.stroke, { Transparency = 0.7, Thickness = 1.5 }, 0.15, Enum.EasingStyle.Quad)
		tweenProps(data.glowStroke, { Transparency = 1 }, 0.15, Enum.EasingStyle.Quad)
	end)
end

stopButton.MouseButton1Click:Connect(function()
	currentEmote = nil
	StopEmoteEvent:FireServer()
	closeWheel()
end)

-- Stop emote on movement
local function onCharacterAdded(character)
	local humanoid = character:WaitForChild("Humanoid")
	humanoid.Running:Connect(function(speed)
		if speed > 0.5 and currentEmote then
			currentEmote = nil
			StopEmoteEvent:FireServer()
		end
	end)
	humanoid.Jumping:Connect(function()
		if currentEmote then
			currentEmote = nil
			StopEmoteEvent:FireServer()
		end
	end)
end

if player.Character then onCharacterAdded(player.Character) end
player.CharacterAdded:Connect(onCharacterAdded)

-- -------------------------------------------
-- MOBILE TOGGLE BUTTON (drawn emote icon, not a letter)
-- -------------------------------------------
local emoteToggleBtn = Instance.new("TextButton")
emoteToggleBtn.Name = "EmoteToggle"
emoteToggleBtn.Size = UDim2.new(0, 48, 0, 48)
emoteToggleBtn.Position = UDim2.new(1, -20, 1, -130)
emoteToggleBtn.AnchorPoint = Vector2.new(1, 1)
emoteToggleBtn.BackgroundColor3 = Color3.fromRGB(138, 100, 214)
emoteToggleBtn.BackgroundTransparency = 0.15
emoteToggleBtn.Text = ""
emoteToggleBtn.Parent = screenGui

local etCorner = Instance.new("UICorner")
etCorner.CornerRadius = UDim.new(0, 14)
etCorner.Parent = emoteToggleBtn

local etStroke = Instance.new("UIStroke")
etStroke.Color = Color3.fromRGB(180, 140, 255)
etStroke.Transparency = 0.5
etStroke.Thickness = 1.5
etStroke.Parent = emoteToggleBtn

-- Draw a small star icon inside the toggle button
local function createSmallStar(parent)
	local b1 = Instance.new("Frame")
	b1.Size = UDim2.new(0, 4, 0, 16)
	b1.Position = UDim2.new(0.5, 0, 0.5, 0)
	b1.AnchorPoint = Vector2.new(0.5, 0.5)
	b1.BackgroundColor3 = Color3.new(1, 1, 1)
	b1.Parent = parent
	Instance.new("UICorner", b1).CornerRadius = UDim.new(0, 2)

	local b2 = Instance.new("Frame")
	b2.Size = UDim2.new(0, 4, 0, 16)
	b2.Position = UDim2.new(0.5, 0, 0.5, 0)
	b2.AnchorPoint = Vector2.new(0.5, 0.5)
	b2.BackgroundColor3 = Color3.new(1, 1, 1)
	b2.Rotation = 90
	b2.Parent = parent
	Instance.new("UICorner", b2).CornerRadius = UDim.new(0, 2)

	local b3 = Instance.new("Frame")
	b3.Size = UDim2.new(0, 3, 0, 12)
	b3.Position = UDim2.new(0.5, 0, 0.5, 0)
	b3.AnchorPoint = Vector2.new(0.5, 0.5)
	b3.BackgroundColor3 = Color3.new(1, 1, 1)
	b3.BackgroundTransparency = 0.2
	b3.Rotation = 45
	b3.Parent = parent
	Instance.new("UICorner", b3).CornerRadius = UDim.new(0, 2)

	local b4 = Instance.new("Frame")
	b4.Size = UDim2.new(0, 3, 0, 12)
	b4.Position = UDim2.new(0.5, 0, 0.5, 0)
	b4.AnchorPoint = Vector2.new(0.5, 0.5)
	b4.BackgroundColor3 = Color3.new(1, 1, 1)
	b4.BackgroundTransparency = 0.2
	b4.Rotation = -45
	b4.Parent = parent
	Instance.new("UICorner", b4).CornerRadius = UDim.new(0, 2)
end

createSmallStar(emoteToggleBtn)

emoteToggleBtn.MouseButton1Click:Connect(function()
	if isOpen then closeWheel() else openWheel() end
end)

emoteToggleBtn.MouseEnter:Connect(function()
	tweenProps(emoteToggleBtn, { BackgroundTransparency = 0 }, 0.1, Enum.EasingStyle.Quad)
end)
emoteToggleBtn.MouseLeave:Connect(function()
	tweenProps(emoteToggleBtn, { BackgroundTransparency = 0.15 }, 0.1, Enum.EasingStyle.Quad)
end)

print("[EmoteWheelGui] Emote wheel initialized. Press B or tap the star button.")
