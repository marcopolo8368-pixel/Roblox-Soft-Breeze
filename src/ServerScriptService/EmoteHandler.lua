--[[
    EmoteHandler.lua
    Location: ServerScriptService
    
    Handles emote play/stop requests from clients.
    Loads animations onto player characters and manages playback.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Wait for remotes to be created
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local PlayEmoteEvent = Remotes:WaitForChild("PlayEmote")
local StopEmoteEvent = Remotes:WaitForChild("StopEmote")

-- -------------------------------------------
-- ANIMATION DEFINITIONS
-- -------------------------------------------
-- Replace these IDs with your own uploaded animation asset IDs.
-- To create custom animations:
--   1. Open Roblox Studio > Avatar > Animation Editor
--   2. Create your pose/animation
--   3. Export (publish) it to get an asset ID
--   4. Paste the ID below

local EmoteAnimations = {
	ChillLay = {
		id = "rbxassetid://0", -- REPLACE: Side-laying relaxed lounge pose
		priority = Enum.AnimationPriority.Action,
		looped = true,
	},
	Stargazer = {
		id = "rbxassetid://0", -- REPLACE: Sitting back, arms behind, looking up
		priority = Enum.AnimationPriority.Action,
		looped = true,
	},
	Meditate = {
		id = "rbxassetid://0", -- REPLACE: Cross-legged meditation pose
		priority = Enum.AnimationPriority.Action,
		looped = true,
	},
	Wave = {
		id = "rbxassetid://5915693819", -- Default Roblox wave
		priority = Enum.AnimationPriority.Action,
		looped = false,
	},
	Vibe = {
		id = "rbxassetid://0", -- REPLACE: Gentle side-to-side sway
		priority = Enum.AnimationPriority.Action,
		looped = true,
	},
	HugReady = {
		id = "rbxassetid://0", -- REPLACE: Arms open welcoming pose
		priority = Enum.AnimationPriority.Action,
		looped = true,
	},
}

-- Track active emote per player
local activeEmotes = {} -- [Player] = AnimationTrack

-- -------------------------------------------
-- PLAY EMOTE
-- -------------------------------------------
PlayEmoteEvent.OnServerEvent:Connect(function(player, emoteName)
	local character = player.Character
	if not character then return end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local emoteData = EmoteAnimations[emoteName]
	if not emoteData then
		warn("[EmoteHandler] Unknown emote: " .. tostring(emoteName))
		return
	end

	-- Stop any currently playing emote
	if activeEmotes[player] then
		activeEmotes[player]:Stop(0.3)
		activeEmotes[player] = nil
	end

	-- Create and play the animation
	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	local animation = Instance.new("Animation")
	animation.AnimationId = emoteData.id

	local track = animator:LoadAnimation(animation)
	track.Priority = emoteData.priority
	track.Looped = emoteData.looped
	track:Play(0.3) -- 0.3s fade-in for smooth transition

	activeEmotes[player] = track

	-- If not looped, clean up when done
	if not emoteData.looped then
		track.Stopped:Connect(function()
			if activeEmotes[player] == track then
				activeEmotes[player] = nil
			end
		end)
	end

	-- Clean up the Animation instance (track keeps reference)
	animation:Destroy()
end)

-- -------------------------------------------
-- STOP EMOTE
-- -------------------------------------------
StopEmoteEvent.OnServerEvent:Connect(function(player)
	if activeEmotes[player] then
		activeEmotes[player]:Stop(0.3)
		activeEmotes[player] = nil
	end
end)

-- Clean up on player leaving
Players.PlayerRemoving:Connect(function(player)
	activeEmotes[player] = nil
end)

print("[EmoteHandler] Emote handler initialized.")
