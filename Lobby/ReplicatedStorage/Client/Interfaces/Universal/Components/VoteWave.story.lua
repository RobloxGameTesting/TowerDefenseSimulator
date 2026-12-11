local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local VoteWave = require(script.Parent.VoteWave)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

return function(p)
	local element = createElement(VoteWave, {
		Title = "Skip Cutscene?",
		YesVotes = 1,
		NoVotes = 2,
		TotalVotes = 4,
		Timer = 1
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end