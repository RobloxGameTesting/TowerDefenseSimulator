local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Seasons = require(ReplicatedStorage.Shared.Data.Seasons)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks
local Components = ReplicatedStorage.Client.Interfaces.Components

local BattlepassButton = require(script.BattlepassButton)
local IconButton = require(Components.IconButton)
local BattlepassItem = require(script.BattlepassItem)
local BattlepassProgress = require(script.BattlepassProgress)
local BattlepassTrack = require(script.BattlepassTrack)
local BattlepassTrackIcon = require(script.BattlepassTrackIcon)
local BattlepassWindow = require(script.BattlepassWindow)

local useCache = require(Hooks.useCache)
local useCountdown = require(Hooks.useCountdown)
local usePersist = require(Hooks.usePersist)
local useReactBindings = require(Hooks.useReactBindings)
local useSound = require(Hooks.useSound)

local useMemo = React.useMemo
local useState = React.useState
local useEffect = React.useEffect
local joinBindings = React.joinBindings
local createElement = React.createElement
local memo = React.memo

local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring
local useTween = ReactFlow.useTween
local useSpring = ReactFlow.useSpring
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation

local function withSound(callback, callback2) -- 8 equivalent calls inferred from this helper
	return function()
		callback()

		if callback2 then
			callback2()
		end
	end
end

local function withSeasonRecord(p)
	return memo(function(p2)
		local name = p2.name or ""
		local data = p2.data or useCache("Seasons", {})

		local record = useMemo(function()
			return data[name]
		end, { data, name })

		if not record then
			return
		end

		local merge = tbl.merge

		local premium = if record then record.battlepass else false
		return createElement(p, merge({}, p2, { record = record, premium = premium }))
	end)
end

local function formatTimer(p: number)
	local v = math.floor(p / 604800)
	local v2 = math.floor(p % 604800 / 86400)

	local v3 = math.floor(p % 86400 / 3600)
	local v4 = math.floor(p % 3600 / 60)
	local v5 = math.floor(p % 60)

	if v > 0 then
		return string.format("%d weeks, %d days", v, v2)
	end

	if v2 > 0 then
		return string.format("%d days, %d hours", v2, v3)
	end

	if v3 > 0 then
		return string.format("%d hours, %d mins", v3, v4)
	end

	if v4 > 0 then
		return string.format("%d mins, %d secs", v4, v5)
	end

	return string.format("%d secs", v5)
end

local v = memo(function(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.0157, 0.657),
		Size = UDim2.fromScale(0.165, 0.451)
	}, {
		regular = createElement(BattlepassTrackIcon, {
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.fromScale(1, 0.483),
			Transparency = props.Transparency,
			icon = props.regularIcon or "Blue",
			style = "Blue",
			text = "Regular",
			clicked = props.regularClicked
		}),
		premium = createElement(BattlepassTrackIcon, {
			Position = UDim2.fromScale(0, 0.53),
			Size = UDim2.fromScale(1, 0.483),
			Transparency = props.Transparency,
			icon = props.premiumIcon or "Golden",
			style = "Golden",
			text = "Premium",
			stars = true,
			clicked = props.premiumClicked
		})
	})
end)

return withSeasonRecord(memo(function(props)
	local name = props.name
	local record = props.record
	local visible = props.Visible ~= false

	local v2 = useSound("Click")
	local state, setState = useState(nil)
	local state2, setState2 = useState(false)

	local state3, setState3 = useState(0)
	local state4, setState4 = useState(0)

	local position, v3 = useSpring({
		damper = 0.5,
		speed = 30,
		start = UDim2.fromScale(0, 0),
		target = UDim2.fromScale(0, 0)
	})

	local subTitlePosition, v4 = useSpring({
		damper = 0.5,
		speed = 15,
		start = UDim2.fromScale(0.0734, 0.162),
		target = UDim2.fromScale(0.0734, 0.162)
	})

	local v5, v6 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.15) }),
			position = Spring({ target = UDim2.fromScale(0.5, 0.5), speed = 20, damper = 0.5 })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.15) }),
			position = Spring({ target = UDim2.fromScale(0.5, 0.65), speed = 20, damper = 0.5 })
		})
	}, { position = UDim2.fromScale(0.5, 0.65), transparency = 1 })

	local v7 = useMemo(function()
		local season = Seasons.Seasons[name]

		setState3(season and season.startsAt and season.startsAt.UnixTimestamp or 0)
		setState4(season and season.endsAt and season.endsAt.UnixTimestamp or 0)

		return season
	end, { name })

	local experience = record and record.experience or 0

	local v8, v9 = usePersist({ "battlepass-xp", name }, experience)

	useEffect(function()
		if visible then
			v9()
		end
	end, { visible })

	local state5, setState5 = useState(function()
		local v10 = 0

		for k, tier in v7.tiers do
			if v8 >= tier.experience then
				v10 = k
			end
		end

		return v10
	end)

	local v10 = useMemo(function()
		local maxExperience = 0

		for _, tier in v7.tiers do
			maxExperience = math.max(maxExperience, tier.experience)
		end

		return maxExperience
	end, { v7 })

	local v11 = useMemo(function()
		if not v7 then
			return {}
		end

		local v11 = math.min(state5 + 1, #v7.tiers)

		local tier2 = v7.tiers[state5]
		local tier = v7.tiers[v11]

		if tier2 == tier then
			tier2 = v7.tiers[state5 - 1]
		end

		return { tier = tier2, nextTier = tier }
	end, { state5, v7 })

	local v12 = useMemo(function()
		local nextTier = v11.nextTier
		local tier = v11.tier

		local v12 = tier and tier.experience or 0
		local experience2 = nextTier and nextTier.experience or 0

		local v13 = { min = v12, max = 0 }

		v12 = nextTier and experience2 - v12 or v12
		v13.max = v12
		return v13
	end, { v8, v11 })

	local items = useMemo(function()
		local v13 = {}
		local v14 = nil

		if not v7 then
			return v13
		end

		for k, tier in v7.tiers do
			local v15 = nil
			local v16 = nil

			for _, reward in tier.rewards do
				if reward.premium then
					v16 = reward
				else
					v15 = reward
				end
			end

			v14 = not v14 and (v15 or v16) or v14
			local insert = tbl.insert

			local regular = v15

			if regular then
				regular = { data = v15, clicked = 0 }

				local function fn()
					setState(v15)
				end

				regular.clicked = withSound(v2, fn) -- inferred equivalent call
			end

			local premium = v16

			if premium then
				premium = { data = v16, clicked = 0 }

				local function fn()
					setState(v16)
				end

				premium.clicked = withSound(v2, fn) -- inferred equivalent call
			end

			insert(v13, { level = k, regular = regular, premium = premium })
		end

		setState(v14)

		return v13
	end, { v7 })

	local mapped = joinBindings({ useCountdown(state3), (useCountdown(state4)) }):map(function(list)
		local v13, v14 = unpack(list)

		if v13 > 0 then
			return `Starts in {formatTimer(v13)}`
		end

		if v14 > 0 then
			return `Ends in {formatTimer(v14)}`
		end

		return "Battlepass has ended!"
	end)

	local v13, v14 = useTween({
		info = TweenInfo.new(0, Enum.EasingStyle.Sine),
		start = v8,
		target = v8
	})

	useEffect(function()
		v3({ force = UDim2.fromScale(0, 5) })
	end, { state })

	useReactBindings(function()
		v4({ force = UDim2.fromScale(0, -0.5) })
	end, { mapped }, {})

	useReactBindings(function(p)
		local v15 = 0

		for k, tier in v7.tiers do
			if tier.experience <= p then
				v15 = k
			end
		end

		setState5(v15)
	end, { v13 }, { v7 })

	useEffect(function()
		if not record then
			return
		end

		local value = v13:getValue()

		local target = math.min(v10, v8)
		local v15 = math.min(v10, value)

		if target < v15 then
			v14({ target = target, info = TweenInfo.new(0) })
			return
		end

		if target == v15 then
			return
		end

		local v16 = math.min(1, (math.max(0.2, math.abs(target - v15) * 0.005)))

		v14({
			target = target,
			info = TweenInfo.new(v16, Enum.EasingStyle.Sine)
		})

		setState2(true)

		local thread = nil
		thread = task.spawn(function()
			task.wait(v16)
			setState2(false)
			thread = nil
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { record, v8 })

	useEffect(function()
		v6(visible and "enable" or "disable")
	end, { visible })

	local v15 = {
		title = v7.name,
		subTitle = mapped,
		subTitlePosition = subTitlePosition,
		render = v7.cover,
		Transparency = v5.transparency,
		Position = v5.position,
		Visible = v5.transparency:map(function(p): boolean
			return p < 1
		end)
	}

	local children = {
		close = createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0),
			Size = UDim2.fromScale(0.044, 0.069),
			Position = UDim2.fromScale(0.982, 0.035),
			Color = Color3.fromRGB(255, 60, 60),
			Transparency = v5.transparency,
			Clicked = withSound(v2, props.close) -- inferred equivalent call
		}),
		gift = createElement(BattlepassButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.18, 0.07),
			Position = UDim2.fromScale(0.099, 0.941),
			text = "Gift Pass",
			icon = 78029059209884,
			background = 136115219080104,
			transparency = v5.transparency,
			clicked = withSound(v2, props.gift) -- inferred equivalent call
		}),
		skip = createElement(BattlepassButton, {
			Size = UDim2.fromScale(0.111, 0.082),
			Position = UDim2.fromScale(0.808, 0.364),
			text = "Skip Level",
			transparency = v5.transparency,
			clicked = withSound(v2, props.skip) -- inferred equivalent call
		}),
		skipAll = createElement(BattlepassButton, {
			Size = UDim2.fromScale(0.111, 0.082),
			Position = UDim2.fromScale(0.929, 0.364),
			text = "Skip All",
			transparency = v5.transparency,
			clicked = withSound(v2, props.skipAll) -- inferred equivalent call
		}),
		progress = createElement(BattlepassProgress, {
			Size = UDim2.fromScale(0.726, 0.093),
			Position = UDim2.fromScale(0.016, 0.317),
			Transparency = v5.transparency,
			level = state5,
			emitter = state2,
			progress = v13:map(function(p)
				return (math.min(v12.max, p - v12.min))
			end),
			maxProgress = v12.max
		}),
		trackIcons = createElement(v, {
			Transparency = v5.transparency,
			regularClicked = withSound(v2, props.regularClicked), -- inferred equivalent call
			premiumClicked = withSound(v2, props.premiumClicked), -- inferred equivalent call
			regularIcon = v7 and v7.regularIcon,
			premiumIcon = v7 and v7.premiumIcon
		}),
		track = 0,
		iconContainer = 0
	}

	local v16 = {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromScale(0.806, 0.59),
		Position = UDim2.fromScale(0.191, 0.679),
		Transparency = v5.transparency,
		Visible = props.Visible,
		level = state5,
		items = items,
		premium = props.premium,
		tiers = 0
	}
	local tiers

	if record then
		tiers = record.tiers
	end

	v16.tiers = tiers
	children.track = createElement(BattlepassTrack, v16)

	children.iconContainer = state
		and createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			Position = position,
			BackgroundTransparency = 1
		}, {
			icon = createElement(BattlepassItem, tbl.merge({}, state, {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.925, -0.1),
				Size = UDim2.fromScale(0.345, 0.568),
				Transparency = v5.transparency,
				ZIndex = 3,
				selection = true
			}), {
				uIGradient = createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.396, 0),
						NumberSequenceKeypoint.new(0.667, 0.581, 0.0938),
						NumberSequenceKeypoint.new(1, 1)
					})
				}),
				uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
			}) or nil
		})
	return createElement(BattlepassWindow, v15, children)
end))