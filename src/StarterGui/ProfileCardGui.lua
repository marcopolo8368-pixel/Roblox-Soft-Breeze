--[[
    ProfileCardGui.lua
    Location: StarterGui (as a LocalScript inside a ScreenGui)
    
    Creates a fully customizable trading-card style profile card system.
    - Press P to edit your own card
    - Hover over a player to see them glow
    - Double-click a player to view their card
    
    Improved card design with gradient backgrounds, glow borders,
    animated mood badges, and cleaner typography.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local SaveProfileCardEvent = Remotes:WaitForChild("SaveProfileCard")
local RequestProfileCardFunc = Remotes:WaitForChild("RequestProfileCard")
local ProfileCardUpdatedEvent = Remotes:WaitForChild("ProfileCardUpdated")

-- -------------------------------------------
-- CONFIGURATION
-- -------------------------------------------
local TOGGLE_KEY = Enum.KeyCode.P
local DOUBLE_CLICK_TIME = 0.35

local COLORS = {
	bg = Color3.fromRGB(8, 8, 16),
	panel = Color3.fromRGB(14, 14, 24),
	input = Color3.fromRGB(24, 24, 42),
	inputFocus = Color3.fromRGB(32, 32, 55),
	accent = Color3.fromRGB(138, 100, 214),
	accentLight = Color3.fromRGB(180, 140, 255),
	accentDark = Color3.fromRGB(90, 60, 160),
	text = Color3.fromRGB(230, 230, 245),
	textDim = Color3.fromRGB(100, 100, 135),
	textMuted = Color3.fromRGB(70, 70, 95),
	success = Color3.fromRGB(80, 200, 120),
	cardBg1 = Color3.fromRGB(16, 16, 30),
	cardBg2 = Color3.fromRGB(30, 22, 50),
}

local MOODS = { "Chill", "Happy", "Vibing", "Sad", "Tired", "Energetic", "Creative", "Thoughtful" }
local MOOD_SYMBOLS = {
	Chill = "~", Happy = "^", Vibing = "?", Sad = "v",
	Tired = "z", Energetic = "!", Creative = "*", Thoughtful = "?",
}

-- -------------------------------------------
-- HELPERS
-- -------------------------------------------
local function tween(instance, props, duration)
	TweenService:Create(instance, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end

local function colorToTable(c3)
	return { math.floor(c3.R * 255), math.floor(c3.G * 255), math.floor(c3.B * 255) }
end

local function tableToColor(t)
	if type(t) == "table" and #t >= 3 then
		return Color3.fromRGB(t[1] or 138, t[2] or 100, t[3] or 214)
	end
	return Color3.fromRGB(138, 100, 214)
end

-- -------------------------------------------
-- SCREEN GUI
-- -------------------------------------------
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ProfileCardGui"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 7
screenGui.Parent = playerGui

-- -------------------------------------------
-- PROFILE CARD DISPLAY COMPONENT
-- -------------------------------------------
local function createCardDisplay(parent, size, position)
	local card = Instance.new("Frame")
	card.Name = "ProfileCard"
	card.Size = size or UDim2.new(0, 230, 0, 320)
	card.Position = position or UDim2.new(0.5, 0, 0.5, 0)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.BackgroundColor3 = COLORS.cardBg1
	card.Parent = parent

	local cardCorner = Instance.new("UICorner")
	cardCorner.CornerRadius = UDim.new(0, 18)
	cardCorner.Parent = card

	-- Glow border
	local cardStroke = Instance.new("UIStroke")
	cardStroke.Name = "CardStroke"
	cardStroke.Thickness = 2
	cardStroke.Transparency = 0.5
	cardStroke.Parent = card

	local strokeGradient = Instance.new("UIGradient")
	strokeGradient.Rotation = 135
	strokeGradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, COLORS.accent),
		ColorSequenceKeypoint.new(0.5, COLORS.accentLight),
		ColorSequenceKeypoint.new(1, COLORS.accentDark),
	})
	strokeGradient.Parent = cardStroke

	-- Background gradient
	local gradient = Instance.new("UIGradient")
	gradient.Name = "BgGradient"
	gradient.Rotation = 155
	gradient.Color = ColorSequence.new(COLORS.cardBg1, COLORS.cardBg2)
	gradient.Parent = card

	-- Top accent bar
	local accentBar = Instance.new("Frame")
	accentBar.Name = "AccentBar"
	accentBar.Size = UDim2.new(1, 0, 0, 4)
	accentBar.BackgroundColor3 = COLORS.accent
	accentBar.BorderSizePixel = 0
	accentBar.Parent = card

	local accentBarCorner = Instance.new("UICorner")
	accentBarCorner.CornerRadius = UDim.new(0, 18)
	accentBarCorner.Parent = accentBar

	-- Avatar circle with glow ring
	local avatarOuter = Instance.new("Frame")
	avatarOuter.Name = "AvatarOuter"
	avatarOuter.Size = UDim2.new(0, 82, 0, 82)
	avatarOuter.Position = UDim2.new(0.5, 0, 0, 28)
	avatarOuter.AnchorPoint = Vector2.new(0.5, 0)
	avatarOuter.BackgroundTransparency = 1
	avatarOuter.Parent = card

	local outerCorner = Instance.new("UICorner")
	outerCorner.CornerRadius = UDim.new(1, 0)
	outerCorner.Parent = avatarOuter

	local outerStroke = Instance.new("UIStroke")
	outerStroke.Name = "AvatarGlow"
	outerStroke.Color = COLORS.accent
	outerStroke.Thickness = 3
	outerStroke.Transparency = 0.3
	outerStroke.Parent = avatarOuter

	local avatarFrame = Instance.new("ImageLabel")
	avatarFrame.Name = "Avatar"
	avatarFrame.Size = UDim2.new(0, 76, 0, 76)
	avatarFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	avatarFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	avatarFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
	avatarFrame.Image = ""
	avatarFrame.Parent = avatarOuter

	local avatarCorner = Instance.new("UICorner")
	avatarCorner.CornerRadius = UDim.new(1, 0)
	avatarCorner.Parent = avatarFrame

	-- Display name
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "DisplayName"
	nameLabel.Size = UDim2.new(1, -24, 0, 24)
	nameLabel.Position = UDim2.new(0.5, 0, 0, 118)
	nameLabel.AnchorPoint = Vector2.new(0.5, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = "Player"
	nameLabel.TextColor3 = COLORS.text
	nameLabel.TextSize = 17
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.Parent = card

	-- Mood badge (pill-shaped)
	local moodBadge = Instance.new("Frame")
	moodBadge.Name = "MoodBadge"
	moodBadge.Size = UDim2.new(0, 100, 0, 24)
	moodBadge.Position = UDim2.new(0.5, 0, 0, 146)
	moodBadge.AnchorPoint = Vector2.new(0.5, 0)
	moodBadge.BackgroundColor3 = COLORS.accent
	moodBadge.BackgroundTransparency = 0.6
	moodBadge.Parent = card

	local moodCorner = Instance.new("UICorner")
	moodCorner.CornerRadius = UDim.new(1, 0)
	moodCorner.Parent = moodBadge

	local moodStroke = Instance.new("UIStroke")
	moodStroke.Color = COLORS.accent
	moodStroke.Transparency = 0.5
	moodStroke.Thickness = 1
	moodStroke.Parent = moodBadge

	local moodLabel = Instance.new("TextLabel")
	moodLabel.Name = "MoodText"
	moodLabel.Size = UDim2.new(1, 0, 1, 0)
	moodLabel.BackgroundTransparency = 1
	moodLabel.Text = "~ Chill"
	moodLabel.TextColor3 = COLORS.text
	moodLabel.TextSize = 11
	moodLabel.Font = Enum.Font.GothamBold
	moodLabel.Parent = moodBadge

	-- Divider with dots
	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.Size = UDim2.new(0.6, 0, 0, 1)
	divider.Position = UDim2.new(0.5, 0, 0, 180)
	divider.AnchorPoint = Vector2.new(0.5, 0)
	divider.BackgroundColor3 = COLORS.accent
	divider.BackgroundTransparency = 0.6
	divider.BorderSizePixel = 0
	divider.Parent = card

	-- Bio
	local bioLabel = Instance.new("TextLabel")
	bioLabel.Name = "Bio"
	bioLabel.Size = UDim2.new(1, -32, 0, 55)
	bioLabel.Position = UDim2.new(0.5, 0, 0, 192)
	bioLabel.AnchorPoint = Vector2.new(0.5, 0)
	bioLabel.BackgroundTransparency = 1
	bioLabel.Text = "Hey, I'm chilling here!"
	bioLabel.TextColor3 = COLORS.textDim
	bioLabel.TextSize = 11
	bioLabel.Font = Enum.Font.Gotham
	bioLabel.TextWrapped = true
	bioLabel.TextYAlignment = Enum.TextYAlignment.Top
	bioLabel.Parent = card

	-- Quote (italic style)
	local quoteLabel = Instance.new("TextLabel")
	quoteLabel.Name = "Quote"
	quoteLabel.Size = UDim2.new(1, -32, 0, 36)
	quoteLabel.Position = UDim2.new(0.5, 0, 0, 252)
	quoteLabel.AnchorPoint = Vector2.new(0.5, 0)
	quoteLabel.BackgroundTransparency = 1
	quoteLabel.Text = ""
	quoteLabel.TextColor3 = COLORS.accentLight
	quoteLabel.TextSize = 10
	quoteLabel.Font = Enum.Font.GothamMedium
	quoteLabel.TextWrapped = true
	quoteLabel.Parent = card

	-- Favorite color dot at bottom
	local colorDot = Instance.new("Frame")
	colorDot.Name = "FavColorDot"
	colorDot.Size = UDim2.new(0, 16, 0, 16)
	colorDot.Position = UDim2.new(0.5, 0, 1, -16)
	colorDot.AnchorPoint = Vector2.new(0.5, 1)
	colorDot.BackgroundColor3 = COLORS.accent
	colorDot.Parent = card

	local dotCorner = Instance.new("UICorner")
	dotCorner.CornerRadius = UDim.new(1, 0)
	dotCorner.Parent = colorDot

	local dotStroke = Instance.new("UIStroke")
	dotStroke.Color = Color3.new(1, 1, 1)
	dotStroke.Transparency = 0.7
	dotStroke.Thickness = 1
	dotStroke.Parent = colorDot

	return card
end

-- -------------------------------------------
-- UPDATE CARD WITH DATA
-- -------------------------------------------
local function updateCardDisplay(card, data, userId)
	if not data then return end

	card:FindFirstChild("DisplayName").Text = data.displayName or "Player"
	card:FindFirstChild("Bio").Text = data.bio or ""

	local mood = data.mood or "Chill"
	local symbol = MOOD_SYMBOLS[mood] or "~"
	card:FindFirstChild("MoodBadge"):FindFirstChild("MoodText").Text = symbol .. "  " .. mood

	if data.quote and data.quote ~= "" then
		card:FindFirstChild("Quote").Text = '"' .. data.quote .. '"'
	else
		card:FindFirstChild("Quote").Text = ""
	end

	-- Colors
	local favColor = tableToColor(data.favoriteColor)
	card:FindFirstChild("FavColorDot").BackgroundColor3 = favColor

	local avatarOuter = card:FindFirstChild("AvatarOuter")
	if avatarOuter then
		local glow = avatarOuter:FindFirstChild("AvatarGlow")
		if glow then glow.Color = favColor end
	end

	-- Accent bar color matches fav color
	local accentBar = card:FindFirstChild("AccentBar")
	if accentBar then accentBar.BackgroundColor3 = favColor end

	-- Card stroke color
	local cardStroke = card:FindFirstChild("CardStroke")
	if cardStroke then
		local sg = cardStroke:FindFirstChildOfClass("UIGradient")
		if sg then
			sg.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, favColor),
				ColorSequenceKeypoint.new(0.5, COLORS.accentLight),
				ColorSequenceKeypoint.new(1, favColor),
			})
		end
	end

	local gradStart = tableToColor(data.bgGradientStart)
	local gradEnd = tableToColor(data.bgGradientEnd)
	card:FindFirstChild("BgGradient").Color = ColorSequence.new(gradStart, gradEnd)

	-- Avatar thumbnail
	if userId then
		task.spawn(function()
			local success, content = pcall(function()
				return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
			end)
			if success and content then
				local avatarOuter2 = card:FindFirstChild("AvatarOuter")
				if avatarOuter2 then
					local avatar = avatarOuter2:FindFirstChild("Avatar")
					if avatar then avatar.Image = content end
				end
			end
		end)
	end
end

-- -------------------------------------------
-- EDITOR PANEL
-- -------------------------------------------
local editorFrame = Instance.new("Frame")
editorFrame.Name = "EditorPanel"
editorFrame.Size = UDim2.new(0, 580, 0, 400)
editorFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
editorFrame.AnchorPoint = Vector2.new(0.5, 0.5)
editorFrame.BackgroundColor3 = COLORS.bg
editorFrame.BackgroundTransparency = 0.02
editorFrame.ClipsDescendants = true
editorFrame.Visible = false
editorFrame.Parent = screenGui

local editorCorner = Instance.new("UICorner")
editorCorner.CornerRadius = UDim.new(0, 18)
editorCorner.Parent = editorFrame

local editorStroke = Instance.new("UIStroke")
editorStroke.Color = Color3.fromRGB(255, 255, 255)
editorStroke.Transparency = 0.88
editorStroke.Thickness = 1
editorStroke.Parent = editorFrame

local editorGrad = Instance.new("UIGradient")
editorGrad.Rotation = 135
editorGrad.Color = ColorSequence.new(Color3.fromRGB(8, 8, 16), Color3.fromRGB(16, 12, 26))
editorGrad.Parent = editorFrame

-- Editor header
local editorTitle = Instance.new("TextLabel")
editorTitle.Size = UDim2.new(0, 200, 0, 24)
editorTitle.Position = UDim2.new(0, 24, 0, 18)
editorTitle.BackgroundTransparency = 1
editorTitle.Text = "EDIT YOUR CARD"
editorTitle.TextColor3 = COLORS.text
editorTitle.TextSize = 15
editorTitle.Font = Enum.Font.GothamBold
editorTitle.TextXAlignment = Enum.TextXAlignment.Left
editorTitle.Parent = editorFrame

-- Close button (drawn X icon)
local closeBtn = Instance.new("TextButton")
closeBtn.Name = "Close"
closeBtn.Size = UDim2.new(0, 32, 0, 32)
closeBtn.Position = UDim2.new(1, -16, 0, 14)
closeBtn.AnchorPoint = Vector2.new(1, 0)
closeBtn.BackgroundColor3 = COLORS.input
closeBtn.Text = ""
closeBtn.Parent = editorFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

-- Draw X from two rotated lines
local xLine1 = Instance.new("Frame")
xLine1.Size = UDim2.new(0, 14, 0, 2)
xLine1.Position = UDim2.new(0.5, 0, 0.5, 0)
xLine1.AnchorPoint = Vector2.new(0.5, 0.5)
xLine1.BackgroundColor3 = COLORS.textDim
xLine1.Rotation = 45
xLine1.BorderSizePixel = 0
xLine1.Parent = closeBtn

local xLine2 = Instance.new("Frame")
xLine2.Size = UDim2.new(0, 14, 0, 2)
xLine2.Position = UDim2.new(0.5, 0, 0.5, 0)
xLine2.AnchorPoint = Vector2.new(0.5, 0.5)
xLine2.BackgroundColor3 = COLORS.textDim
xLine2.Rotation = -45
xLine2.BorderSizePixel = 0
xLine2.Parent = closeBtn

-- Left side: Form fields
local formFrame = Instance.new("Frame")
formFrame.Name = "FormFields"
formFrame.Size = UDim2.new(0, 300, 0, 320)
formFrame.Position = UDim2.new(0, 24, 0, 56)
formFrame.BackgroundTransparency = 1
formFrame.Parent = editorFrame

-- Right side: Card preview
local previewCard = createCardDisplay(editorFrame, UDim2.new(0, 210, 0, 300), UDim2.new(1, -135, 0.5, 14))

-- -------------------------------------------
-- FORM FIELD CREATOR
-- -------------------------------------------
local formInputs = {}
local yOffset = 0

local function createFormField(label, fieldName, placeholder, maxLength, multiline)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, 0, 0, 14)
	lbl.Position = UDim2.new(0, 0, 0, yOffset)
	lbl.BackgroundTransparency = 1
	lbl.Text = string.upper(label)
	lbl.TextColor3 = COLORS.textMuted
	lbl.TextSize = 10
	lbl.Font = Enum.Font.GothamBold
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = formFrame
	yOffset += 18

	local inputHeight = multiline and 54 or 32

	local inputBg = Instance.new("Frame")
	inputBg.Size = UDim2.new(1, 0, 0, inputHeight)
	inputBg.Position = UDim2.new(0, 0, 0, yOffset)
	inputBg.BackgroundColor3 = COLORS.input
	inputBg.Parent = formFrame

	local inputCorner = Instance.new("UICorner")
	inputCorner.CornerRadius = UDim.new(0, 10)
	inputCorner.Parent = inputBg

	local inputStroke = Instance.new("UIStroke")
	inputStroke.Color = COLORS.accent
	inputStroke.Transparency = 0.85
	inputStroke.Thickness = 1
	inputStroke.Parent = inputBg

	local textBox = Instance.new("TextBox")
	textBox.Name = fieldName
	textBox.Size = UDim2.new(1, -18, 1, -6)
	textBox.Position = UDim2.new(0, 9, 0, 3)
	textBox.BackgroundTransparency = 1
	textBox.Text = ""
	textBox.PlaceholderText = placeholder or ""
	textBox.TextColor3 = COLORS.text
	textBox.PlaceholderColor3 = COLORS.textDim
	textBox.TextSize = 12
	textBox.Font = Enum.Font.Gotham
	textBox.TextXAlignment = Enum.TextXAlignment.Left
	textBox.TextYAlignment = multiline and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center
	textBox.TextWrapped = multiline or false
	textBox.MultiLine = multiline or false
	textBox.ClearTextOnFocus = false
	textBox.Parent = inputBg

	formInputs[fieldName] = textBox
	yOffset += inputHeight + 12

	-- Focus effects
	textBox.Focused:Connect(function()
		tween(inputStroke, { Transparency = 0.3 })
		tween(inputBg, { BackgroundColor3 = COLORS.inputFocus })
	end)
	textBox.FocusLost:Connect(function()
		tween(inputStroke, { Transparency = 0.85 })
		tween(inputBg, { BackgroundColor3 = COLORS.input })
	end)

	-- Live preview update
	textBox:GetPropertyChangedSignal("Text"):Connect(function()
		local text = textBox.Text
		if maxLength and #text > maxLength then
			textBox.Text = string.sub(text, 1, maxLength)
		end
		updatePreview()
	end)

	return textBox
end

-- -------------------------------------------
-- CREATE FORM FIELDS
-- -------------------------------------------
createFormField("Display Name", "displayName", "Your name...", 30)
createFormField("Bio", "bio", "Tell us about yourself...", 100, true)
createFormField("Favorite Quote", "quote", "Your favorite quote...", 60)

-- Mood selector
local moodLbl = Instance.new("TextLabel")
moodLbl.Size = UDim2.new(1, 0, 0, 14)
moodLbl.Position = UDim2.new(0, 0, 0, yOffset)
moodLbl.BackgroundTransparency = 1
moodLbl.Text = "MOOD"
moodLbl.TextColor3 = COLORS.textMuted
moodLbl.TextSize = 10
moodLbl.Font = Enum.Font.GothamBold
moodLbl.TextXAlignment = Enum.TextXAlignment.Left
moodLbl.Parent = formFrame
yOffset += 18

local moodContainer = Instance.new("Frame")
moodContainer.Size = UDim2.new(1, 0, 0, 58)
moodContainer.Position = UDim2.new(0, 0, 0, yOffset)
moodContainer.BackgroundTransparency = 1
moodContainer.Parent = formFrame

local moodButtons = {}
local selectedMood = "Chill"

for i, mood in ipairs(MOODS) do
	local row = math.floor((i - 1) / 4)
	local col = (i - 1) % 4

	local moodBtn = Instance.new("TextButton")
	moodBtn.Name = mood
	moodBtn.Size = UDim2.new(0, 70, 0, 26)
	moodBtn.Position = UDim2.new(0, col * 75, 0, row * 30)
	moodBtn.BackgroundColor3 = COLORS.input
	moodBtn.Text = (MOOD_SYMBOLS[mood] or "") .. " " .. mood
	moodBtn.TextSize = 10
	moodBtn.TextColor3 = COLORS.text
	moodBtn.Font = Enum.Font.GothamBold
	moodBtn.Parent = moodContainer

	local mCorner = Instance.new("UICorner")
	mCorner.CornerRadius = UDim.new(0, 8)
	mCorner.Parent = moodBtn

	moodButtons[mood] = moodBtn

	moodBtn.MouseButton1Click:Connect(function()
		selectedMood = mood
		for m, btn in pairs(moodButtons) do
			if m == mood then
				tween(btn, { BackgroundColor3 = COLORS.accent })
			else
				tween(btn, { BackgroundColor3 = COLORS.input })
			end
		end
		updatePreview()
	end)
end

-- -------------------------------------------
-- SAVE BUTTON
-- -------------------------------------------
local saveBtn = Instance.new("TextButton")
saveBtn.Name = "Save"
saveBtn.Size = UDim2.new(0, 110, 0, 36)
saveBtn.Position = UDim2.new(0, 24, 1, -22)
saveBtn.AnchorPoint = Vector2.new(0, 1)
saveBtn.BackgroundColor3 = COLORS.accent
saveBtn.Text = "SAVE"
saveBtn.TextSize = 13
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.Font = Enum.Font.GothamBold
saveBtn.Parent = editorFrame

local saveCorner = Instance.new("UICorner")
saveCorner.CornerRadius = UDim.new(0, 10)
saveCorner.Parent = saveBtn

local saveStroke = Instance.new("UIStroke")
saveStroke.Color = COLORS.accentLight
saveStroke.Transparency = 0.5
saveStroke.Thickness = 1
saveStroke.Parent = saveBtn

-- -------------------------------------------
-- PREVIEW UPDATE
-- -------------------------------------------
function updatePreview()
	local data = {
		displayName = formInputs.displayName.Text ~= "" and formInputs.displayName.Text or player.DisplayName,
		bio = formInputs.bio.Text,
		mood = selectedMood,
		quote = formInputs.quote.Text,
		favoriteColor = { 138, 100, 214 },
		bgGradientStart = { 16, 16, 30 },
		bgGradientEnd = { 30, 22, 50 },
	}
	updateCardDisplay(previewCard, data, player.UserId)
end

-- -------------------------------------------
-- VIEWER (for viewing other players' cards)
-- -------------------------------------------
local viewerOverlay = Instance.new("Frame")
viewerOverlay.Name = "ViewerOverlay"
viewerOverlay.Size = UDim2.new(1, 0, 1, 0)
viewerOverlay.BackgroundColor3 = Color3.new(0, 0, 0)
viewerOverlay.BackgroundTransparency = 0.4
viewerOverlay.Visible = false
viewerOverlay.ZIndex = 50
viewerOverlay.Parent = screenGui

local viewerCloseBtn = Instance.new("TextButton")
viewerCloseBtn.Size = UDim2.new(1, 0, 1, 0)
viewerCloseBtn.BackgroundTransparency = 1
viewerCloseBtn.Text = ""
viewerCloseBtn.ZIndex = 50
viewerCloseBtn.Parent = viewerOverlay

-- "Click anywhere to close" hint
local closeHint = Instance.new("TextLabel")
closeHint.Size = UDim2.new(0, 200, 0, 20)
closeHint.Position = UDim2.new(0.5, 0, 1, -40)
closeHint.AnchorPoint = Vector2.new(0.5, 1)
closeHint.BackgroundTransparency = 1
closeHint.Text = "Click anywhere to close"
closeHint.TextColor3 = Color3.fromRGB(130, 130, 160)
closeHint.TextSize = 11
closeHint.Font = Enum.Font.Gotham
closeHint.ZIndex = 52
closeHint.Parent = viewerOverlay

local viewerCard = createCardDisplay(viewerOverlay, UDim2.new(0, 250, 0, 340), UDim2.new(0.5, 0, 0.5, 0))
viewerCard.ZIndex = 51

-- Set all children ZIndex
for _, child in ipairs(viewerCard:GetDescendants()) do
	if child:IsA("GuiObject") then
		child.ZIndex = 51
	end
end

viewerCloseBtn.MouseButton1Click:Connect(function()
	viewerOverlay.Visible = false
end)

-- -------------------------------------------
-- OPEN / CLOSE EDITOR
-- -------------------------------------------
local isEditorOpen = false

local function openEditor()
	if isEditorOpen then return end
	isEditorOpen = true
	editorFrame.Visible = true
	editorFrame.Size = UDim2.new(0, 580, 0, 10)
	editorFrame.BackgroundTransparency = 1
	tween(editorFrame, {
		Size = UDim2.new(0, 580, 0, 400),
		BackgroundTransparency = 0.02,
	}, 0.3)

	-- Load current data
	task.spawn(function()
		local currentData = RequestProfileCardFunc:InvokeServer(player.UserId)
		if currentData then
			formInputs.displayName.Text = currentData.displayName or player.DisplayName
			formInputs.bio.Text = currentData.bio or ""
			formInputs.quote.Text = currentData.quote or ""
			selectedMood = currentData.mood or "Chill"
			for m, btn in pairs(moodButtons) do
				btn.BackgroundColor3 = (m == selectedMood) and COLORS.accent or COLORS.input
			end
		else
			formInputs.displayName.Text = player.DisplayName
		end
		updatePreview()
	end)
end

local function closeEditor()
	if not isEditorOpen then return end
	isEditorOpen = false
	tween(editorFrame, {
		Size = UDim2.new(0, 580, 0, 10),
		BackgroundTransparency = 1,
	}, 0.2)
	task.delay(0.22, function()
		if not isEditorOpen then
			editorFrame.Visible = false
		end
	end)
end

closeBtn.MouseButton1Click:Connect(closeEditor)

closeBtn.MouseEnter:Connect(function()
	tween(closeBtn, { BackgroundColor3 = Color3.fromRGB(180, 50, 50) })
end)
closeBtn.MouseLeave:Connect(function()
	tween(closeBtn, { BackgroundColor3 = COLORS.input })
end)

-- Save handler
saveBtn.MouseButton1Click:Connect(function()
	local profileData = {
		displayName = formInputs.displayName.Text ~= "" and formInputs.displayName.Text or player.DisplayName,
		bio = formInputs.bio.Text,
		mood = selectedMood,
		quote = formInputs.quote.Text,
		favoriteColor = { 138, 100, 214 },
		bgGradientStart = { 16, 16, 30 },
		bgGradientEnd = { 30, 22, 50 },
		cardStyle = "default",
	}

	SaveProfileCardEvent:FireServer(profileData)

	-- Visual feedback
	saveBtn.Text = "SAVED!"
	tween(saveBtn, { BackgroundColor3 = COLORS.success }, 0.15)
	task.delay(1.5, function()
		saveBtn.Text = "SAVE"
		tween(saveBtn, { BackgroundColor3 = COLORS.accent }, 0.15)
	end)
end)

saveBtn.MouseEnter:Connect(function()
	tween(saveBtn, { BackgroundTransparency = 0.15 })
	tween(saveStroke, { Transparency = 0.2 })
end)
saveBtn.MouseLeave:Connect(function()
	tween(saveBtn, { BackgroundTransparency = 0 })
	tween(saveStroke, { Transparency = 0.5 })
end)

-- -------------------------------------------
-- HOVER GLOW ON PLAYER CHARACTERS
-- -------------------------------------------
local mouse = player:GetMouse()
local currentHighlight = nil
local currentHighlightChar = nil

RunService.RenderStepped:Connect(function()
	if isEditorOpen then return end

	local target = mouse.Target
	if not target then
		if currentHighlight then
			currentHighlight:Destroy()
			currentHighlight = nil
			currentHighlightChar = nil
		end
		return
	end

	local character = nil
	local current = target
	for _ = 1, 5 do
		if not current then break end
		if current:FindFirstChildOfClass("Humanoid") then
			character = current
			break
		end
		current = current.Parent
	end

	local targetPlayer = character and Players:GetPlayerFromCharacter(character)

	if targetPlayer and targetPlayer ~= player then
		if currentHighlightChar ~= character then
			if currentHighlight then
				currentHighlight:Destroy()
			end

			local highlight = Instance.new("Highlight")
			highlight.Name = "ProfileHoverGlow"
			highlight.Adornee = character
			highlight.FillColor = COLORS.accent
			highlight.FillTransparency = 0.85
			highlight.OutlineColor = COLORS.accentLight
			highlight.OutlineTransparency = 0.3
			highlight.DepthMode = Enum.HighlightDepthMode.Occluded
			highlight.Parent = character

			currentHighlight = highlight
			currentHighlightChar = character
		end
	else
		if currentHighlight then
			currentHighlight:Destroy()
			currentHighlight = nil
			currentHighlightChar = nil
		end
	end
end)

-- -------------------------------------------
-- DOUBLE-CLICK TO VIEW CARD
-- -------------------------------------------
local lastClickTime = 0
local lastClickTarget = nil

mouse.Button1Down:Connect(function()
	if isEditorOpen then return end

	local target = mouse.Target
	if not target then return end

	local character = nil
	local current = target
	for _ = 1, 5 do
		if not current then break end
		if current:FindFirstChildOfClass("Humanoid") then
			character = current
			break
		end
		current = current.Parent
	end

	if not character then return end

	local targetPlayer = Players:GetPlayerFromCharacter(character)
	if not targetPlayer or targetPlayer == player then return end

	local now = tick()
	if lastClickTarget == character and (now - lastClickTime) < DOUBLE_CLICK_TIME then
		lastClickTime = 0
		lastClickTarget = nil

		task.spawn(function()
			local cardData = RequestProfileCardFunc:InvokeServer(targetPlayer.UserId)
			if cardData then
				updateCardDisplay(viewerCard, cardData, targetPlayer.UserId)
				viewerOverlay.Visible = true
			end
		end)
	else
		lastClickTime = now
		lastClickTarget = character
	end
end)

-- Listen for real-time profile updates
ProfileCardUpdatedEvent.OnClientEvent:Connect(function(userId, data)
	if viewerOverlay.Visible then
		updateCardDisplay(viewerCard, data, userId)
	end
end)

-- -------------------------------------------
-- PUBLIC API (via _G globals for FeaturesHubGui)
-- -------------------------------------------
_G.OpenProfileEditor = openEditor
_G.CloseProfileEditor = closeEditor

print("[ProfileCardGui] Profile card system initialized. Double-click/tap players to view.")
