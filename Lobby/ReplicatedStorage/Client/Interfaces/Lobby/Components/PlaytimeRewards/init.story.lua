local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement

controls = { canSeeAds = true }

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = controls,
	story = function(p)
		return createElement(parentModule, {
			playtime = 2000,
			claimed = { true, false, true, false, false, false },
			onClaimed = function(p2: number)
				print("Claimed reward at index:", p2)
			end,
			onClose = function()
				print("Closed")
			end,
			videoStates = { "claimed", "claim", "locked" },
			onVideoClaimed = function(p2: number)
				print("Claimed video reward at index:", p2)
			end,
			timeUntilVideoReset = 86400 - workspace:GetServerTimeNow() % 86400,
			canSeeAds = p.controls.canSeeAds,
			rewardInfo = {
				"1x Low Tier Chest (??%)",
				"2x Low Tier Chest (??%)",
				"1x Mid Tier Chest (??%)",
				"2x Mid Tier Chest (??%)",
				"1x High Tier Chest (??%)"
			},
			onRewardInfoSelected = function(p2: number)
				print("Selected reward info at index:", p2)
			end
		})
	end
}