local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

local BattlepassBanner = require(Components.Battlepass.BattlepassBanner)
local Battlepass = require(Components.Battlepass)
local BattlepassGift = require(Components.Battlepass.BattlepassGift)

local useAttribute = require(Hooks.useAttribute)
local useFFlag = require(Hooks.useFFlag)
local useNetworkCall = require(Hooks.useNetworkCall)
local useReactBindings = require(Hooks.useReactBindings)
local useScale = require(Hooks.useScale)
local useView = require(Hooks.useView)
local useViewEnabled = require(Hooks.useViewEnabled)

local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local createElement = React.createElement
local useMemo = React.useMemo

local LocalPlayer = Players.LocalPlayer

return function()
	local v = useAttribute(LocalPlayer, "DailySpinShown")

	local v2 = useFFlag("battlepass.enabled", true)
	local name = useFFlag("battlepass.name", "Operation I.C.E")
	local v3 = math.max(1, useScale(1.4, nil, nil, true))

	local v4 = useViewEnabled("Battlepass")
	local v5, v6 = useView(true)

	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local state3, setState3 = useState(true)
	local v7 = useNetworkCall("Seasons", true)

	local v8 = useMemo(function()
		return Seasons.Seasons[name]
	end, { name })

	local v9 = useMemo(function()
		return {
			startTime = v8 and v8.startsAt and v8.startsAt.UnixTimestamp or 0,
			endTime = v8 and v8.endsAt and v8.endsAt.UnixTimestamp or 0
		}
	end, { v8 })

	useReactBindings(function(p)
		setState3(p == "Hotbar" or p == "")
	end, { v5 })

	useEffect(function()
		local startTime = v9.startTime
		local endTime = v9.endTime

		if not v2 then
			return
		end

		local flag = true
		local thread = task.spawn(function()
			while flag do
				local serverTimeNow = workspace:GetServerTimeNow()
				local v10

				if startTime > 0 and endTime > 0 then
					if startTime <= serverTimeNow then
						v10 = serverTimeNow <= endTime
					else
						v10 = false
					end
				elseif endTime > 0 then
					v10 = serverTimeNow < endTime
				else
					v10 = startTime <= serverTimeNow
				end

				setState(v10)
				task.wait(1)
			end
		end)

		return function()
			flag = false

			if thread then
				task.cancel(thread)
			end
		end
	end, { v2, v9 })

	useEffect(function()
		if not v4 then
			setState2(false)
		end
	end, { v4 })

	local onGift = useCallback(function(p)
		local v10, v11 = v7("GiftBattlepass", name, p)

		if not v10 then
			ViewController:notifyError(v11 or "Failed to gift battlepass")
		end
	end, { name })
	local closed = useCallback(function()
		setState2(false)
	end, {})
	local premiumClicked = useCallback(function()
		local v10, v11 = v7("BuyBattlepass", name)

		if not v10 then
			ViewController:notifyError(v11 or "Failed to gift battlepass")
		end
	end, { name })
	local gift = useCallback(function()
		setState2(true)
	end, {})
	local close = useCallback(function()
		v6("Hotbar")
	end, {})
	local skip = useCallback(function()
		v7("BuyNextRank", name)
	end, { name })
	local skipAll = useCallback(function()
		v7("BuyAllRank", name)
	end, { name })

	local element = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = false
	}, {
		banner = createElement(BattlepassBanner, {
			Visible = state3 and state and v ~= true,
			name = name,
			clicked = useCallback(function()
				v6("Battlepass")
			end, {})
		}),
		scaled = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(v3, v3),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1
			},
			{
				gift = v4 and state2 and state and createElement(BattlepassGift, {
					Visible = true,
					Size = UDim2.fromScale(0.2759, 0.475),
					onGift = onGift,
					closed = closed
				}) or nil,
				battlepass = not state3 and v4 and not state2 and state and createElement(Battlepass, {
					Visible = true,
					name = name,
					premiumClicked = premiumClicked,
					gift = gift,
					close = close,
					skip = skip,
					skipAll = skipAll
				}) or nil
			}
		)
	})

	if v2 then
		return element
	end

	if not v4 then
		return
	end

	v6("Hotbar")
end