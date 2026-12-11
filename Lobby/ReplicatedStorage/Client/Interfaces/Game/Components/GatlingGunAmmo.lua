local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Shared = ReplicatedStorage.Shared
local Packages = ReplicatedStorage.Packages

local BaseComponents = script.Parent.BaseComponents

local Hooks = Interfaces.Hooks

local React = require(Shared.UI.React)
local ReactFlow = require(Packages.ReactFlow)

local useReactBindings = require(Hooks.useReactBindings)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Container = require(BaseComponents.Container)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local createElement = React.createElement
local useRef = React.useRef
local joinBindings = React.joinBindings
local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring

local udim = UDim2.fromOffset(55, 55)

return React.memo(function(props)
	local v, v2 = useSpring({ start = 0, speed = 25, damper = 0.7 })

	local v3, v4 = useSpring({ start = 0, speed = 20, damper = 0.8 })

	local v5, v6 = useSpring({ start = 0, speed = 20, damper = 0.8 })

	local v7 = useRef(0)
	local v8 = useRef(0)

	local scale, v9 = useSpring({ start = 0, speed = 15, damper = 0.5 })
	local rotation, v10 = useSpring({ start = 0, speed = 4, damper = 1 })

	local v11, _ = React.useBinding(props.Size)

	local thread = nil

	useReactBindings(function(p)
		if p then
			v9({ target = 1 })
			thread = task.spawn(function()
				for i = 1, 12 do
					v10({
						target = i * -360 * 4
					})
					task.wait(1)
				end
			end)
		else
			if thread then
				task.cancel(thread)
				thread = nil
			end

			v10({ target = 0 })
			v9({ target = 0 })
		end
	end, { props.Reloading })

	useReactBindings(function(current, p)
		local v12 = current / math.max(1, p)
		v2({ target = v12 })

		if v7.current ~= v12 then
			v4({ force = 10 })
		end

		if current < v8.current then
			v6({ force = 10 })
		end

		v7.current = v12
		v8.current = current
	end, { props.Ammo, props.MaxAmmo })

	local v12, v13 = useSpring({
		start = props.Visible and 0 or 1,
		speed = 25,
		damper = 0.8
	})

	local transparency = useTransparencyModifier(props.Transparency)(v12)

	useEffect(function()
		v13({
			target = props.Visible and 0 or 1
		})

		if props.Visible then
			v4({ force = 10 })
			v6({ force = 10 })
		end
	end, { props.Visible })

	return createElement(Container, {
		Size = joinBindings({ v11, scale }):map(function(list)
			return list[1]:Lerp(udim, list[2])
		end),
		Position = v3:map(function(p)
			return props.Position + UDim2.fromScale(0, p / 30)
		end),
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = joinBindings({ props.Reloading, scale }):map(function(list)
			local _ = list[1]
			local v14 = math.clamp(list[2], 0, 1)
			return Color3.fromRGB(0, 0, 0):Lerp(Color3.fromRGB(255, 59, 85), v14)
		end),
		BackgroundTransparency = joinBindings({ props.Reloading, scale }):map(function(list)
			local _ = list[1]
			local item = list[2]
			return 0.4 * (1 - item) + 0.2 * item
		end),
		CornerRadius = 4,
		StrokeColor = Color3.fromRGB(255, 255, 255),
		StrokeThickness = 1,
		Transparency = transparency,
		Visible = transparency:map(function(p): boolean
			return p < 0.99
		end)
	}, {
		reloadImage = createElement("ImageLabel", {
			Image = "rbxassetid://128060292631196",
			Size = UDim2.fromOffset(50, 50),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Rotation = rotation,
			Visible = props.Visible
		}, {
			uIscale = createElement("UIScale", { Scale = scale })
		}),
		valueText = createElement(TextLabel, {
			Size = UDim2.new(1, 0, 1, -4),
			Position = v5:map(function(p)
				return UDim2.fromScale(0.5 + p / 4, 0.5)
			end),
			ZIndex = 2,
			Text = joinBindings({ props.Ammo, props.MaxAmmo }):map(function(list)
				return `{list[1]}/{list[2]}`
			end),
			FontWeight = "Black",
			StrokeColor = Color3.new(0, 0, 0),
			StrokeThickness = 1,
			Transparency = transparency,
			Visible = props.Reloading:map(function(p): boolean
				return not p
			end)
		}),
		fillBar = createElement(Container, {
			Size = v:map(function(p)
				local v14 = math.min(p, 1)
				return UDim2.new(v14, -4, 1, -4)
			end),
			Visible = joinBindings({ v, props.Reloading }):map(function(list): boolean
				local item = list[1]
				local item2 = list[2]
				return item > 0 and not item2
			end),
			CornerRadius = 10
		}, {
			fillFrame = createElement(Container, {
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = v3:map(function(p)
					local v14 = math.max(p * 5, 0)
					return Color3.fromRGB(255, 170, 0):Lerp(Color3.new(1, 1, 1), v14)
				end),
				BackgroundTransparency = 0,
				CornerRadius = 3,
				Transparency = transparency
			})
		})
	})
end, function(p, p2): boolean
	return p.Visible == p2.Visible
end)