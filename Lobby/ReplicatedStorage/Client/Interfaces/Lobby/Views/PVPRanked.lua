local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Lobby.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local PVPRankedNew = require(Components.PVPRankedNew)

local useCache = require(Hooks.useCache)
local useFFlag = require(Hooks.useFFlag)
local usePersist = require(Hooks.usePersist)
local useScale = require(Hooks.useScale)
local useView = require(Hooks.useView)
local useViewEnabled = require(Hooks.useViewEnabled)

local useState = React.useState
local useEffect = React.useEffect
local useCallback = React.useCallback
local createElement = React.createElement
local useTween = ReactFlow.useTween

return function()
	local v = useViewEnabled("PVPRanked")

	local v2 = useFFlag("pvp.ranked-enabled", nil, { enabled = v })
	local v3 = math.max(1, useScale(1.4, nil, nil, true))
	local state, setState = useState(false)

	local _, v4 = useView(true)

	local completedRanks = useCache("RankedPVPRating.Ranks", {})
	local period = useCache("RankedPVPRating.Period", {})

	local v5, v6 = usePersist({ "pvp-xp" }, (useCache("RankedPVPRating.Rating.Rating", 0)))

	local rank, v7 = useTween({
		info = TweenInfo.new(0, Enum.EasingStyle.Sine),
		start = v5,
		target = v5
	})

	useEffect(function()
		if v then
			v6()
		end
	end, { v })

	useEffect(function()
		local target = v5
		local value = rank:getValue()

		if not v then
			return
		end

		if target < value then
			v7({ target = target, info = TweenInfo.new(0) })
			return
		end

		if target == value then
			return
		end

		local v8 = math.min(2, (math.max(0.2, math.abs(target - value) * 0.005)))

		v7({
			target = target,
			info = TweenInfo.new(v8, Enum.EasingStyle.Sine)
		})

		setState(true)

		local thread = nil
		thread = task.spawn(function()
			task.wait(v8)
			setState(false)
			thread = nil
		end)

		return function()
			if thread then
				task.cancel(thread)
			end

			v7({ target = rank:getValue(), info = TweenInfo.new(0) })

			setState(false)
		end
	end, { v5, v })

	local element = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Active = false
	}, {
		scaled = createElement(
			"Frame",
			{
				Size = UDim2.fromScale(v3, v3),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1
			},
			{
				pvpRanked = createElement(PVPRankedNew, {
					Visible = v,
					completedRanks = completedRanks,
					rank = rank,
					period = period,
					emitter = state,
					close = useCallback(function()
						v4("Hotbar")
					end, {})
				})
			}
		)
	})

	if v2 then
		return element
	end

	if v and v2 == false then
		v4("Hotbar")
	end
end