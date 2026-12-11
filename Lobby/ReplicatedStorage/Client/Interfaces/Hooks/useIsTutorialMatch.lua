local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TutorialMatch = require(ReplicatedStorage.Shared.Modules.TutorialMatch)
local useGameStateValue = require(script.Parent.useGameStateValue)

return function()
	return TutorialMatch(
		useGameStateValue("Tutorial", false),
		useGameStateValue("StoryChapter"),
		(useGameStateValue("GameMode", ""))
	)
end