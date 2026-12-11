local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

return {
	displayName = "Committed",
	description = "Every placement is final, you cannot sell towers",
	icon = 117561617617200,
	rewardMultiplier = 0.1,
	canToggle = true,
	onEnableServer = function(_, object, _)
		GameState.Unsellable = true
		GameState.Replicator:Set("Unsellable", true)

		object:Mark(function()
			GameState.Unsellable = false
			GameState.Replicator:Set("Unsellable", false)
		end)
	end
}