local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local ds = DataStoreService:GetDataStore("PlayerLevels")
local XP_PER_MINUTE = 10
local BASE_XP_FOR_LEVEL = 100

local function getXPForLevel(level)
	return BASE_XP_FOR_LEVEL + (level - 1) * 50
end

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Parent = leaderstats

	local xp = Instance.new("IntValue")
	xp.Name = "XP"
	xp.Parent = leaderstats

	-- Load data
	local success, data = pcall(function()
		return ds:GetAsync(player.UserId)
	end)

	if success and data then
		level.Value = data.level or 1
		xp.Value = data.xp or 0
	end

	-- XP gain loop
	local lastXPTime = tick()
	local connection
	connection = RunService.Heartbeat:Connect(function()
		if tick() - lastXPTime >= 60 then  -- Every minute
			xp.Value += XP_PER_MINUTE
			lastXPTime = tick()

			-- Level up check
			while xp.Value >= getXPForLevel(level.Value + 1) do
				xp.Value -= getXPForLevel(level.Value + 1)
				level.Value += 1
			end
		end
	end)

	player.AncestryChanged:Connect(function()
		if not player.Parent then
			connection:Disconnect()
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	local success = pcall(function()
		ds:SetAsync(player.UserId, {
			level = player.leaderstats.Level.Value,
			xp = player.leaderstats.XP.Value
		})
	end)
end)

game:BindToClose(function()
	for _, player in Players:GetPlayers() do
		-- Save logic here (same as above)
	end
end)