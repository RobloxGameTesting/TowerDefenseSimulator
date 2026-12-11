local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local useReactBindings = require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Container = require(BaseComponents.Container)
local TextLabel = require(BaseComponents.TextLabel)

local createElement = React.createElement
local useRef = React.useRef
local joinBindings = React.joinBindings
local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring

return React.memo(function(props)
	local v, v2 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v3, v4 = useSpring({ start = 0, speed = 20, damper = 0.8 })

	local v5, v6 = useSpring({ start = 0, speed = 20, damper = 0.8 })

	local v7 = useRef(0)
	local v8 = useRef(0)

	useReactBindings(function(current, p)
		local v9 = current / math.max(1, p)
		v2({ target = v9 })

		if current < v8.current or p <= current and v7.current ~= v9 then
			v4({ force = 10 })
		end

		if current < v8.current then
			v6({ force = 10 })
		end

		v7.current = v9
		v8.current = current
	end, { props.Ammo, props.MaxAmmo })

	local v9, v10 = useSpring({
		start = props.Visible and 0 or 1,
		speed = 25,
		damper = 0.8
	})

	local transparency = useTransparencyModifier(props.Transparency)(v9)

	useEffect(function()
		v10({
			target = props.Visible and 0 or 1
		})

		if props.Visible then
			v4({ force = 10 })
			v6({ force = 10 })
		end
	end, { props.Visible })

	return createElement(Container, {
		Size = props.Size,
		Position = v3:map(function(p)
			return props.Position + UDim2.fromScale(0, p / 30)
		end),
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.4,
		CornerRadius = 4,
		StrokeColor = Color3.fromRGB(255, 255, 255),
		StrokeThickness = 1,
		Transparency = transparency,
		Visible = transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		valueText = createElement(TextLabel, {
			Size = UDim2.new(1, 0, 1, -4),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5 + p / 4, 0.5)
			end),
			ZIndex = 2,
			Text = props.ammoText or joinBindings({ props.Ammo, props.MaxAmmo }):map(function(list)
				local item = list[1]
				local item2 = list[2]
				return string.format("%d/%d", item, item2)
			end),
			FontWeight = "Black",
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 1,
			Transparency = transparency
		}),
		fillBar = createElement(Container, {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = v:map(function(p)
				local v11 = math.min(p, 1)
				return UDim2.new(v11, -4, 1, -4)
			end),
			Visible = v:map(function(p): boolean
				return p > 0.01
			end),
			CornerRadius = 10
		}, {
			fillFrame = createElement(Container, {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = v3:map(function(p)
					local v11 = math.max(p * 5, 0)
					return Color3.fromRGB(255, 170, 0):Lerp(Color3.new(1, 1, 1), v11)
				end),
				BackgroundTransparency = 0,
				CornerRadius = 3,
				Transparency = transparency
			})
		})
	})
end, function(p, p2): boolean
	return p.Visible == p2.Visible and p.ammoText == p2.ammoText
end)