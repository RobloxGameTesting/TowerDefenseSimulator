local AdService = game:GetService("AdService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local PlaytimeChestData = require(ReplicatedStorage.Shared.Modules.PlaytimeChestData)
local PlaytimeRewardData = require(ReplicatedStorage.Shared.Modules.PlaytimeRewardData)

local PlaytimeRewards = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.PlaytimeRewards)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useViewEnabled = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewEnabled)

local channel = NewNetwork.Channel("PlaytimeRewards")

local v = {
	Enum.AdAvailabilityResult.PlayerIneligible,
	Enum.AdAvailabilityResult.DeviceIneligible,
	Enum.AdAvailabilityResult.PublisherIneligible,
	Enum.AdAvailabilityResult.ExperienceIneligible
}

local v2 = {
	TimescaleTickets = "Time Scale Ticket(s)",
	SpinTickets = "Spin Ticket(s)",
	Experience = "XP"
}

local function isIneligible(adAvailabilityResult): boolean -- 1 equivalent call inferred from this helper
	for _, v3 in v do
		if adAvailabilityResult == v3 then
			return true
		end
	end

	return false
end

local function checkForAds(): boolean
	local success, result = pcall(function()
		return AdService:GetAdAvailabilityNowAsync(Enum.AdFormat.RewardedVideo)
	end)

	if success and result.AdAvailabilityResult == Enum.AdAvailabilityResult.IsAvailable then
		return true
	end

	if not success then
		return false
	end

	if isIneligible(result.AdAvailabilityResult) then -- inferred equivalent call
	end

	return false
end

local function processChestData(items)
	if not items then
		return {}
	end

	local v3 = {}

	for _, item in items do
		local value = item.value
		local weight = item.weight
		local amount = nil
		local v4

		if value.type == "stat" then
			v4 = value.stat
			amount = value.amount
		elseif value.type == "crate" or value.type == "consumable" then
			v4 = value.name
			amount = value.amount
		elseif value.type == "nametag" or value.type == "emote" then
			v4 = value.name
		elseif value.type == "skin" then
			v4 = value.skin
		else
			v4 = "Unknown Reward"
		end

		if v2[v4] then
			v4 = v2[v4]
		end

		local v5 = string.format("%.0f%%", weight * 100)
		local text

		if amount then
			text = `{amount}x {v4} ({v5})`
		elseif value.type == "crate" or value.type == "consumable" then
			text = `1x {v4} ({v5})`
		else
			text = `{v4} ({v5})`
		end

		table.insert(v3, { text = text, weight = weight })
	end

	table.sort(v3, function(a, b): boolean
		return a.weight > b.weight
	end)

	local texts = {}

	for _, v4 in v3 do
		table.insert(texts, v4.text)
	end

	return texts
end

local function Playtime()
	local state, setState = React.useState(false)
	local v3, v4 = useViewEnabled("PlaytimeRewards")
	local ref = React.useRef(false)

	React.useEffect(function()
		if ref.current or v3 == false then
			return
		end

		ref.current = true
		task.spawn(function()
			setState(checkForAds())
		end)
	end, { v3 })

	local v5 = useCache("PlaytimeRewards", {
		TimePlayedSeconds = 0,
		Claimed = {},
		CycleStartTime = 0,
		VideosClaimed = {}
	})

	local videoStates = React.useMemo(function()
		local count = #PlaytimeRewardData
		local videosClaimed = v5.VideosClaimed or {}
		local result = {}
		local maxValue = 0

		for i = 1, count do
			result[i] = "locked"
		end

		for k, v6 in videosClaimed do
			if not v6 then
				continue
			end

			result[k] = "claimed"
			maxValue = math.max(maxValue, k)
		end

		local v6 = maxValue + 1

		if v6 <= count then
			result[v6] = "claim"
		end

		return result
	end, { v5.VideosClaimed })

	local state2, setState2 = React.useState(function()
		return processChestData(PlaytimeChestData[PlaytimeRewardData[1].reward])
	end)

	local state3, setState3 = React.useState(1)

	if not v3 then
		return nil
	end

	local timeUntilVideoReset = not (v5.CycleStartTime > 0) and 0
		or math.max(0, v5.CycleStartTime + 86400 - workspace:GetServerTimeNow())

	return React.createElement(PlaytimeRewards, {
		claimed = v5.Claimed or {},
		playtime = v5.TimePlayedSeconds or 0,
		onClaimed = function(p: number)
			channel:invokeServer("ClaimReward", p)
		end,
		onClose = function()
			v4("Hotbar")
		end,
		videoStates = videoStates,
		onVideoClaimed = function(p: number)
			channel:invokeServer("ClaimVideo", p)
		end,
		timeUntilVideoReset = timeUntilVideoReset,
		canSeeAds = state,
		onRewardInfoSelected = function(p: number)
			local v6 = processChestData(PlaytimeChestData[PlaytimeRewardData[p].reward])

			setState3(p)
			setState2(v6)
		end,
		rewardInfo = state2,
		selectedRewardInfoIndex = state3
	})
end

return Playtime