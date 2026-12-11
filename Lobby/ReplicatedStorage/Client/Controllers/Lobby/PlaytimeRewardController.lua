local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local UnboxingController = require(ReplicatedStorage.Client.Controllers.Shared.UnboxingController)

local channel = NewNetwork.Channel("PlaytimeRewards")

local function presentReward(item)
	local kind = item.type
	local v, v2

	if kind == "stat" then
		v, v2 = UnboxingController.GetMetadataForReward("Stat", item.stat, item.amount)
		v2.rewardSound = ""
		v2.exclusivity = "Currency"
		v2.exclusivityColor = Color3.fromRGB(255, 215, 0)
	elseif kind == "crate" then
		v, v2 = UnboxingController.GetMetadataForReward("Crate", item.name)
		v2.rewardSound = ""
		v2.rewardScale = 0.25

		if item.amount and item.amount > 1 then
			v2.name = `x{item.amount} {v2.name} Crates`
		end

		v2.exclusivity = "Crate"
		v2.exclusivityColor = Color3.fromRGB(100, 149, 237)
	elseif kind == "consumable" then
		v, v2 = UnboxingController.GetMetadataForReward("Consumable", item.name)
		v2.rewardSound = ""

		if item.amount and item.amount > 1 then
			v2.name = `x{item.amount} {v2.name}`
		end
	else
		if kind == "nametag" then
			v, v2 = UnboxingController.GetMetadataForReward("Tag", item.name)
		elseif kind == "emote" then
			v, v2 = UnboxingController.GetMetadataForReward("Emote", item.name)
		else
			if kind ~= "skin" then
				warn(`Unknown reward type: {kind}`)
				return Promise.resolve()
			end

			v, v2 = UnboxingController.GetMetadataForReward("Skin", item.tower, item.skin)
		end

		v2.rewardSound = ""
	end

	return Promise.new(function(callback)
		local finished = v2.finished
		function v2.finished()
			if finished then
				finished()
			end

			callback()
		end

		UnboxingController.Present(v, v2)
	end)
end

local PlaytimeRewardController = {
	init = function()
		channel:onEvent("OnRewardClaimed", function(items)
			local v = {}

			for _, item in items do
				table.insert(v, presentReward(item))
			end

			Promise.all(v):catch(function(p)
				warn(`Error presenting playtime rewards: {p}`)
			end)
		end)
	end
}

task.spawn(PlaytimeRewardController.init)
return PlaytimeRewardController