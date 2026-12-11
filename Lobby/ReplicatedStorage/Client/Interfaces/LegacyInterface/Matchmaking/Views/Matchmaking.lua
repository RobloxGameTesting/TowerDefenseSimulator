local Controllers = script.Parent.Parent.Parent.Controllers

local KickPlayers = require(script.Parent.KickPlayers)
local MatchmakingController = require(Controllers.MatchmakingController)
local ModeSelection = require(script.Parent.ModeSelection)
local ViewController = require(Controllers.ViewController)

return function(_)
	ViewController:init()
	MatchmakingController:init()

	local frame = Instance.new("Frame")
	frame.BackgroundTransparency = 1
	frame.Size = UDim2.fromScale(1, 1)

	local kickPlayers = KickPlayers({})
	kickPlayers.Parent = frame

	local modeSelection = ModeSelection({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5)
	})

	modeSelection.Parent = frame

	return frame
end