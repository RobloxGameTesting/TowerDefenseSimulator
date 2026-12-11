local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks

local RangeRing = require(Interfaces.Game.Components.NewTowerRange.Classes.RangeRing)
local React = require(Shared.UI.React)

local useOneShot = require(Hooks.useOneShot)
local useReactBindings = require(Hooks.useReactBindings)

local useRef = React.useRef
local joinBindings = React.joinBindings
local createElement = React.createElement

local function isBinding(lineColor): boolean -- 3 equivalent calls inferred from this helper
	return typeof(lineColor) == "table" and lineColor.getValue ~= nil
end

local function ControlledRangeRingParts(data): nil
	local radius = data.Radius
	local lineColor = data.LineColor
	local lineSize = data.LineSize or RangeRing.DefaultLineSize
	local lineOffset = data.LineOffset or RangeRing.DefaultLineOffset
	local lineTransparency = data.LineTransparency
	local parentRef = data.ParentRef
	local offset = data.Offset or Vector3.new(0, 0, 0)
	local disableFill = data.DisableFill == true

	local v = useRef(nil)

	local useBinding = React.useBinding
	local binding = isBinding(lineColor) -- inferred equivalent call
	local v2

	if binding then
		v2 = Color3.new(1, 1, 1)
	else
		v2 = lineColor
	end

	local v3, v4 = useBinding(v2)

	if isBinding(lineColor) then -- inferred equivalent call
		v3 = lineColor
	end

	React.useEffect(function()
		if not isBinding(lineColor) then -- inferred equivalent call
			v4(lineColor)
		end
	end, { lineColor })

	useReactBindings(function(p)
		local current = v.current

		if current then
			current:SetRadius(p)
		end
	end, { radius }, {})

	useReactBindings(function(p)
		local current = v.current

		if current then
			current:SetColor(p)
		end
	end, { v3 }, {})

	React.useEffect(function()
		local current = RangeRing.new({
			Color = v3:getValue(),
			DisableFill = disableFill,
			FillTransparency = data.FillTransparency,
			LineOffset = lineOffset,
			LineSize = lineSize,
			LineTransparency = lineTransparency,
			Offset = offset,
			ParentRef = parentRef,
			Radius = radius:getValue()
		})

		v.current = current

		return function()
			v.current = nil
			current:Destroy()
		end
	end, {
		parentRef,
		offset,
		lineSize,
		lineOffset,
		lineTransparency,
		data.FillTransparency,
		v3,
		disableFill
	})

	return nil
end

return React.memo(function(props)
	local radius = props.Radius
	local color = props.Color
	local offset = props.Offset
	local parentRef = props.ParentRef

	local state, setState = React.useState(function(): boolean
		return radius:getValue() > 0
	end)

	useReactBindings(function(p)
		setState(p > 0)
	end, { radius }, {})

	local v = useRef()
	local v2, v3 = useOneShot(0, 1, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 0, true)

	useReactBindings(function(current)
		if v.current ~= current then
			v.current = current
			v3()
		end
	end, { radius }, {})

	if state then
		return createElement(ControlledRangeRingParts, {
			Radius = joinBindings({ radius, v2 }):map(function(list)
				return list[1] * list[2]
			end),
			LineColor = color,
			DisableFill = props.DisableFill,
			FillTransparency = props.FillTransparency,
			LineOffset = props.LineOffset,
			LineSize = props.LineSize,
			LineTransparency = props.LineTransparency,
			ParentRef = parentRef,
			Offset = offset
		})
	end
end)