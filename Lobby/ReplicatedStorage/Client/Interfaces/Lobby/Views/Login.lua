local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Icons = require(ReplicatedStorage.Client.Interfaces.Icons)
local LoginStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.LoginStore)
local LoginWindow = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.Login.LoginWindow)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
local SharedDailyRewards = require(ReplicatedStorage.Shared.Modules.SharedDailyRewards)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local createElement = React.createElement
local channel = NewNetwork.Channel("DailySpin", {
	functions = { "RedeemReward" }
})

local v = {
	Coins = { Icons.CoinsTiny, Icons.CoinsSmall, Icons.CoinsChest, Icons.CoinsChestBig },
	Gems = { Icons.GemsTiny, Icons.GemsSmall, Icons.GemsChest, Icons.GemsChestBig },
	Experience = Icons.Experience,
	Timescale = Icons.Timescale,
	Spin = Icons.Spin
}

local function mapCurrencyIcon(p: string, value: number)
	local v2 = v[p]

	if not v2 then
		return
	end

	if not v2 or typeof(v2) ~= "table" then
		return v2
	end

	local v3 = v2[1]

	if typeof(value) ~= "number" then
		return v3
	end

	if value >= 1000 then
		return v2[4]
	end

	if value >= 100 then
		return v2[3]
	end

	return if value >= 10 then v2[2] else v3
end

local function getRewardData(dailyReward)
	local amount = nil

	local kind = dailyReward.type
	local value = dailyReward.value
	local name, icon

	if kind == "Currency" then
		name = value[1]
		amount = value[2]
		local v2 = v[name]

		if v2 then
			if v2 and typeof(v2) == "table" then
				icon = v2[1]

				if typeof(amount) == "number" then
					if amount >= 1000 then
						icon = v2[4]
					elseif amount >= 100 then
						icon = v2[3]
					elseif amount >= 10 then
						icon = v2[2]
					end
				end
			else
				icon = v2
			end
		end

		return { icon = icon, name = name, amount = amount }
	elseif kind == "Consumable" then
		local asset = Asset("Consumables", value[1])
		name = asset.Name
		icon = asset.Icon

		return { icon = icon, name = name, amount = amount }
	else
		if kind ~= "Crate" then
			warn(`Unknown daily reward type: {kind}`)
			return
		end

		local asset = Asset("NewCrates", value[1])

		if asset.DisplayName and asset.DisplayName ~= "" then
			name = asset.DisplayName
		else
			name = value[1]
		end

		icon = asset.Icon

		return { icon = icon, name = name, amount = amount }
	end
end

return function()
	local v2 = useCharmSelector(LoginStore.getState, function(p)
		return p
	end)

	local v3, v4 = useViewEnabled("Login")

	local v5 = not useFFlag("daily.disabled", false, { enabled = v3 })
	local v6 = useFFlag("daily.rewards", SharedDailyRewards.DailyRewards, { enabled = v3 })

	local dailyRewards = SharedDailyRewards.GetDailyRewards(v6)

	local day = v2.day or 1
	local claimed = v2.claimed or 0
	local count = #dailyRewards

	local v7 = claimed < day

	local ceil = Math.ceil(Math.wrap(day, count) / 7)
	local v8 = (Math.ceil(day / count) - 1) * count

	local rewards = {}

	for k, dailyReward in dailyRewards do
		local v9 = v8 + k
		local ceil2 = Math.ceil(k / 7)

		local rewardData = getRewardData(dailyReward)

		if not rewardData then
			continue
		end

		if not rewards[ceil2] then
			rewards[ceil2] = {}
		end

		table.insert(rewards[ceil2], {
			day = v9,
			claimed = v9 <= claimed,
			icon = rewardData.icon,
			amount = rewardData.amount,
			rewardWeek = ceil2,
			rewardDay = v9
		})
	end

	return createElement(LoginWindow, {
		Visible = v3,
		claimable = v7 and v5,
		rewards = rewards,
		day = day,
		week = ceil,
		clicked = function()
			if not v7 then
				v4("Hotbar")

				return
			end

			if not v5 then
				Notification.Error("Daily rewards are currently disabled, please try again later!")
			end

			local v9, v10 = channel:invokeServer("RedeemReward")

			if not v9 then
				Notification.Error(v10 or "An error occured while claiming your reward, please try again later!")
				return
			end

			LoginStore.setClaimed(day)

			Notification.Create({
				Text = `You've claimed your day {day} reward!`
			})

			task.delay(2, function()
				if ViewController:getCurrentView() == "Login" then
					v4("Hotbar")
				end
			end)
		end
	})
end