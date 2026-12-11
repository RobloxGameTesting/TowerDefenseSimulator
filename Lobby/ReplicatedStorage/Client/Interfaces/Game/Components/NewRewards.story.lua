local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local NewRewards = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewRewards)
local React = require(ReplicatedStorage.Shared.UI.React)

local function Story(p)
	local state, setState = React.useState(false)

	React.useEffect(function()
		local thread = task.delay(3, function()
			setState(true)
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return React.createElement(NewRewards, {
		towers = { Medic = "Mermaid", Assassin = "Default" },
		isPVP = false,
		gameMode = "Halloween2026",
		currentTeam = Enum2.Team.Red,
		winningTeam = Enum2.Team.Red,
		hasVIP = p.controls.hasVIP,
		previousLevel = 1,
		newLevel = 6,
		currentXP = 0,
		xpEarned = 1000,
		visible = state,
		won = true,
		vipPrice = 400,
		adVisible = true,
		adText = "Claim 2x Rewards!",
		tryAgain = false,
		playAgain = true,
		canContinue = p.controls.continue,
		adClicked = function()
			print("ad")
		end,
		returnToLobbyClicked = function() end,
		playAgainClicked = function() end,
		continueClicked = function() end,
		tryAgainClicked = function() end,
		vipClicked = function() end,
		gameStats = {
			{ title = "Time Completed:", value = "5m 32s" },
			{ title = "Map:", value = "Grass Isle" },
			{ title = "Enemies Killed", value = "1,340" },
			{ title = "Damage Dealt", value = "25,340" },
			{ title = "Total Cash Earned", value = "3,400" }
		},
		rewards = {
			{ stat = "Coins", amount = 3, type = "stat" },
			{ stat = "Gems", amount = 300, type = "stat" },
			{ stat = "Experience", amount = 300, type = "stat" },
			{ tower = "Medic", type = "tower" }
		},
		stars = 2
	})
end

return {
	react = React,
	reactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox),
	controls = { hasVIP = false, continue = true },
	story = Story
}