local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local createElement = React.createElement
local useRef = React.useRef
local useTween = ReactFlow.useTween

return (React.memo(function(props)
	local radius = props.Radius
	local baseRadius = props.BaseRadius
	local zIndex = props.ZIndex or 1
	local fillTransparency = props.FillTransparency or 0.9
	local lineTransparency = props.LineTransparency or props.DisableFill and 0.75 or 0

	local v, v2 = useTween({
		info = TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		start = 0,
		target = 1
	})

	local v3 = useRef(nil)

	useReactBindings(function(baseRadius2, radius2)
		local current = v3.current

		if current and current.baseRadius == baseRadius2 and current.radius == radius2 then
			return
		end

		v3.current = { baseRadius = baseRadius2, radius = radius2 }

		v2({
			start = 0,
			target = baseRadius2 == 0 and 0 or radius2 / baseRadius2
		})
	end, { baseRadius, radius })

	local mapped = v:map(function(p)
		return UDim2.new(p, -20, p, -20)
	end)

	return createElement(React.Fragment, {}, {
		rangeFill = createElement("SurfaceGui", {
			Enabled = mapped:map(function(p): boolean
				return p.X.Scale > 0.001
			end),
			ClipsDescendants = true,
			Face = Enum.NormalId.Top,
			LightInfluence = 0,
			Brightness = 1.5,
			MaxDistance = 1000,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			ZOffset = 0.01 * zIndex
		}, {
			content = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = mapped,
				BackgroundColor3 = props.Color,
				BackgroundTransparency = props.DisableFill and 1 or fillTransparency,
				BorderSizePixel = 0
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			})
		}),
		rangeOutline = createElement("SurfaceGui", {
			Enabled = mapped:map(function(p): boolean
				return p.X.Scale > 0.001
			end),
			AlwaysOnTop = true,
			ClipsDescendants = true,
			Face = Enum.NormalId.Top,
			LightInfluence = 0,
			Brightness = 1.5,
			MaxDistance = 1000,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
			ZOffset = 0.01 * zIndex
		}, {
			content = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = mapped,
				BackgroundColor3 = props.Color,
				BackgroundTransparency = 1,
				BorderSizePixel = 0
			}, {
				corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				stroke = createElement("UIStroke", {
					Thickness = 5,
					Transparency = lineTransparency,
					Color = props.Color
				})
			})
		})
	})
end))