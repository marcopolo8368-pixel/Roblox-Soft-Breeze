--[[
    SetupRemotes.lua
    Location: ServerScriptService
    
    Creates all RemoteEvents and RemoteFunctions used across features.
    Runs once on server start before any client scripts need them.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Create a folder to organize all remotes
local RemotesFolder = Instance.new("Folder")
RemotesFolder.Name = "Remotes"
RemotesFolder.Parent = ReplicatedStorage

-- -------------------------------------------
-- PROFILE CARD SYSTEM
-- -------------------------------------------
local SaveProfileCard = Instance.new("RemoteEvent")
SaveProfileCard.Name = "SaveProfileCard"
SaveProfileCard.Parent = RemotesFolder

local RequestProfileCard = Instance.new("RemoteFunction")
RequestProfileCard.Name = "RequestProfileCard"
RequestProfileCard.Parent = RemotesFolder

local ProfileCardUpdated = Instance.new("RemoteEvent")
ProfileCardUpdated.Name = "ProfileCardUpdated"
ProfileCardUpdated.Parent = RemotesFolder

print("[SetupRemotes] All remote events created successfully.")
