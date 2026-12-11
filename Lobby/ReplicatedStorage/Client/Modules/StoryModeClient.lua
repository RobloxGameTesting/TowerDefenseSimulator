local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local StoryModeSerialization = require(ReplicatedStorage.Shared.Modules.StoryModeSerialization)

local channel = NewNetwork.Channel("Chapters")
local StoryModeClient = {}

function StoryModeClient.getProgress()
	return StoryModeSerialization.deserialize(channel:invokeServer("GetProgress"))
end

function StoryModeClient.getPartyStoryAvailability()
	return StoryModeSerialization.deserializePartyAvailability(channel:invokeServer("GetPartyStoryAvailability"))
end

return StoryModeClient