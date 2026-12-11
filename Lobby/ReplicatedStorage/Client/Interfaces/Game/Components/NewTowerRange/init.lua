local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Modules = Shared.Modules
local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local SharedGameConstants = require(Modules.SharedGameConstants)

local RangeRingPositioner = require(Interfaces.Game.Components.NewTowerRange.Classes.RangeRingPositioner)

local DefaultRangeRing = require(Interfaces.Game.Components.NewTowerRange.DefaultRangeRing)
local TowerBoundary = require(Interfaces.Game.Components.NewTowerRange.TowerBoundary)

local useReactBinding = require(Hooks.useReactBinding)

local createElement = React.createElement
local useEffect = React.useEffect
local useMemo = React.useMemo
local useRef = React.useRef

local v = RangeRingPositioner.new()
local modulesByName = {}

for _, moduleScript in script.Custom:GetChildren() do
	local name = moduleScript.Name
	local module = require(moduleScript)
	modulesByName[name] = module
end

local function createDefaultRangeRing(radius, baseRadius, color, parentRef, disableFill: boolean, isLowQuality: boolean, zIndex: number, fillTransparency: number?, lineTransparency: number?, lineSize: Vector3?, lineOffset: number?) -- 3 equivalent calls inferred from this helper
	return createElement(DefaultRangeRing, {
		Radius = radius,
		BaseRadius = baseRadius,
		Color = color,
		ParentRef = parentRef,
		DisableFill = disableFill,
		FillTransparency = fillTransparency,
		isLowQuality = isLowQuality,
		LineOffset = lineOffset,
		LineSize = lineSize,
		LineTransparency = lineTransparency,
		ZIndex = zIndex
	})
end

local function getAnchorPartProps(size, ref) -- 2 equivalent calls inferred from this helper
	return {
		Size = size,
		Anchored = true,
		CanCollide = false,
		CanQuery = false,
		CanTouch = false,
		CastShadow = false,
		Massless = true,
		Transparency = 1,
		ref = ref
	}
end

local memo = React.memo(function(data)
	local radius, v2 = useReactBinding(data.Radius or 0)

	useEffect(function()
		v2(data.Radius or 0)
	end, { data.Radius })

	return createDefaultRangeRing(
		radius,
		data.BaseRadius,
		data.Color,
		data.ParentRef,
		data.DisableFill,
		data.isLowQuality,
		data.ZIndex,
		data.FillTransparency,
		data.LineTransparency,
		data.LineSize,
		data.LineOffset
	)
end)

local function getMaxExtraRadius(extraRings) -- 1 equivalent call inferred from this helper
	local maxValue = 0

	for _, item in extraRings do
		local radius = item.Radius

		if typeof(radius) == "number" then
			maxValue = math.max(maxValue, radius)
		end
	end

	return maxValue
end

local function NewTowerRange(props)
	local tower = props.Tower or ""
	local target = props.Target
	local showOnlyBoundary = props.ShowOnlyBoundary or false
	local disableFill = props.DisableFill or false
	local isLowQuality = props.isLowQuality or false
	local model = props.Model
	local extraRings = props.ExtraRings or {}
	local v2
	local maxExtraRadius = getMaxExtraRadius(extraRings) -- inferred equivalent call

	if typeof(target) == "Instance" then
		v2 = target:IsA("BasePart") or target:IsA("Attachment")
	else
		v2 = false
	end

	assert(v2, "Target part must be a BasePart or Attachment")

	local child = ReplicatedStorage.Content.Tower:FindFirstChild(tower)
	local Stats

	if child then
		Stats = require(child.Stats)
	end

	local isValid = props.Valid == nil or props.Valid

	local function getColor() -- 1 equivalent call inferred from this helper
		return isValid and (props.BorderColor or Color3.new(1, 1, 1)) or Color3.new(1, 0, 0)
	end

	local color = getColor() -- inferred equivalent call
	local rangeColor, setRangeColor = useReactBinding(color)

	local v3 = false
	local v4 = modulesByName[tower]
	local childRing = nil

	if v4 and v4.RequiresTowerReplicator == true and not (model and model:FindFirstChild("TowerReplicator")) then
		v4 = nil
	end

	local v5 = isValid == false and 0 or props.Deadzone or 0
	local v6 = isValid == false and 0 or props.Buildzone or 0
	local range, v7 = useReactBinding(props.Range or 16)
	local deadzone, v8 = useReactBinding(v5)
	local buildzone, v9 = useReactBinding(v6)

	local v10, v11 = useReactBinding(props.Boundary or SharedGameConstants.DEFAULT_BOUNDARY_SIZE)
	local flightRange, v12 = useReactBinding(props.FlightRange or 0)
	local baseRadius = useMemo(function()
		return range:map(function(p)
			return (math.max(p, maxExtraRadius))
		end)
	end, { range, maxExtraRadius })

	local v13 = useRef()
	local v14 = useRef(nil)

	useEffect(function()
		setRangeColor(color)
	end, { color })

	useEffect(function()
		v7(props.Range or 16)
		v11(props.Boundary or SharedGameConstants.DEFAULT_BOUNDARY_SIZE)
		v12(props.FlightRange or 0)

		if isValid == false then
			v8(0)
			v9(0)
		else
			v8(props.Deadzone or 0)
			v9(props.Buildzone or 0)
		end
	end, {
		props.Range,
		props.Boundary,
		props.FlightRange,
		props.Deadzone,
		props.Buildzone,
		isValid
	})
	local v15, v16

	if v4 then
		if v4.Color and isValid then
			v15 = v4.Color
			v16 = v15
			rangeColor = v16
		else
			v16 = rangeColor
			v15 = v16
		end

		local v17 = isLowQuality and v4.ShowDefaultRingWhenLowQuality == true

		if v4.HideDefaultRing == true then
			v3 = not v17
		else
			v3 = false
		end

		childRing = createElement(v4.Render, {
			Range = range,
			RangeRef = v13,
			RangeColor = rangeColor,
			SetRangeColor = setRangeColor,
			BorderColor = v15,
			Deadzone = deadzone,
			Buildzone = buildzone,
			Boundary = v10,
			FlightRange = flightRange,
			Target = target,
			Tower = tower,
			Model = model,
			IsValid = isValid,
			Stats = Stats and Stats.Stats.Default.Defaults,
			isLowQuality = isLowQuality,
			QualityMode = props.QualityMode
		})
	else
		v16 = color
		v15 = v16
	end

	useEffect(function()
		v:Register(v13, v14, target)

		return function()
			v:Unregister(v13, v14)
		end
	end, { target })

	local children = { childRing = childRing }

	if not v3 then
		children.range = createDefaultRangeRing( -- inferred equivalent call
			range,
			baseRadius,
			v16,
			v13,
			disableFill,
			isLowQuality,
			1,
			props.FillTransparency,
			props.LineTransparency,
			props.LineSize,
			props.LineOffset
		)

		children.buildzone = createDefaultRangeRing( -- inferred equivalent call
			buildzone,
			baseRadius,
			Color3.fromRGB(255, 170, 0),
			v13,
			disableFill,
			isLowQuality,
			2,
			props.FillTransparency,
			props.LineTransparency,
			props.LineSize,
			props.LineOffset
		)

		children.deadzone = createDefaultRangeRing( -- inferred equivalent call
			deadzone,
			baseRadius,
			Color3.fromRGB(255, 0, 0),
			v13,
			disableFill,
			isLowQuality,
			3,
			props.FillTransparency,
			props.LineTransparency,
			props.LineSize,
			props.LineOffset
		)
	end

	for k, extraRing in extraRings do
		local radius = extraRing.Radius or 0
		local v17 = extraRing.ShowWhenInvalid == nil or extraRing.ShowWhenInvalid

		if radius <= 0 or not (isValid or v17) then
			continue
		end

		children[`extra_{extraRing.Key or k}`] = createElement(memo, {
			Radius = radius,
			BaseRadius = baseRadius,
			Color = extraRing.Color or Color3.new(1, 1, 1),
			ParentRef = v13,
			DisableFill = extraRing.DisableFill == nil or extraRing.DisableFill,
			FillTransparency = extraRing.FillTransparency,
			isLowQuality = isLowQuality,
			LineOffset = extraRing.LineOffset,
			LineSize = extraRing.LineSize,
			LineTransparency = extraRing.LineTransparency,
			ZIndex = extraRing.ZIndex or 3 + k
		})
	end

	local size = useMemo(function()
		return baseRadius:map(function(p)
			return (Vector3.new(p * 2, 0, p * 2))
		end)
	end, { baseRadius })

	local size2 = useMemo(function()
		return v10:map(function(p)
			local v17 = p * (showOnlyBoundary and 2 or 1)
			return (Vector3.new(v17, 0, v17))
		end)
	end, { v10, showOnlyBoundary })

	return createElement(React.Fragment, {}, {
		Boundary = createElement("Part", getAnchorPartProps(size2, v14), { -- inferred equivalent call
			boundary = createElement(TowerBoundary, {
				Radius = v10,
				Color = v15,
				ShowOnlyBoundary = showOnlyBoundary
			})
		}),
		Main = not showOnlyBoundary and createElement("Part", getAnchorPartProps(size, v13), children) -- inferred equivalent call
	})
end

return NewTowerRange