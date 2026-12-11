local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Client = ReplicatedStorage.Client
local Hooks = Client.Interfaces.Hooks
local Components = Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)
require(ReplicatedStorage.Shared.Modules.Signal)

local ImageLabel = require(Components.ImageLabel)

local useFontScale = require(Hooks.useFontScale)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local Tween = ReactFlow.Tween
local Spring = ReactFlow.Spring
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local memo = React.memo
local useEffect = React.useEffect
local useState = React.useState
local useCallback = React.useCallback
local createElement = React.createElement

local v = memo(function(props)
	local v, v2 = React.useBinding(0)
	local textSize = useFontScale({ scale = 1.1 })

	local color = props.color or Color3.fromRGB(255, 255, 255)
	local lerped = color:Lerp(Color3.new(0, 0, 0), 0.98)

	local joined = Sift.Dictionary.join({
		AnchorPoint = Vector2.new(0, 0),
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(0, 1)
	}, props.native or {})

	local v3, v4 = useGroupAnimation({
		enable = useAnimation({
			position = Spring({ target = UDim2.fromScale(0, 0), speed = 20 }),
			anchorPoint = Spring({ target = Vector2.new(0, 0), speed = 20 }),
			transparency = Tween({
				target = 0,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
			})
		}),
		disable = useAnimation({
			position = Tween({
				target = UDim2.fromScale(1, 0),
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
			}),
			anchorPoint = Tween({
				target = Vector2.new(0, 0),
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
			}),
			transparency = Tween({
				target = 1,
				info = TweenInfo.new(0.2, Enum.EasingStyle.Sine)
			})
		})
	}, {
		position = UDim2.fromScale(-1, 4),
		anchorPoint = Vector2.new(0, 1),
		transparency = 1,
		scale = 1
	})

	local v5 = useTransparencyModifier(v3.transparency)

	useEffect(function()
		v4("enable")
	end, {})

	useEffect(function()
		local thread

		if props.remove then
			v4("disable")

			thread = task.delay(0.3, function()
				if props.destroy then
					props.destroy()
				end
			end)
		else
			thread = nil
		end

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { props.remove })

	local v6 = {
		BackgroundTransparency = 1,
		AnchorPoint = v3.anchorPoint,
		Size = UDim2.fromScale(1, 0),
		Position = v3.position,
		AutomaticSize = Enum.AutomaticSize.Y
	}
	local v7 = {
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8)
		}),
		scale = createElement("UIScale", { Scale = v3.scale }),
		icon = 0,
		text = 0
	}
	local icon

	if props.icon then
		local v8 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ImageTransparency = v5(0),
			Image = 0,
			Size = 0,
			ScaleType = 0,
			LayoutOrder = -1
		}
		local image

		if typeof(props.icon) == "number" then
			image = `rbxassetid://{props.icon}`
		else
			image = props.icon
		end

		v8.Image = image

		v8.Size = v:map(function(p: number)
			return UDim2.fromOffset(p * 1.6, p * 1.6)
		end)

		v8.ScaleType = Enum.ScaleType.Fit
		icon = createElement(ImageLabel, v8, {
			aspectRatio = createElement("UIAspectRatioConstraint")
		})
	end

	v7.icon = icon

	v7.text = createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.XY,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.104225, -0.0833333),
		AnchorPoint = Vector2.new(0.5, 0.5),
		RichText = true,
		Size = UDim2.fromScale(0, 0),
		Text = props.text,
		TextColor3 = color,
		TextWrapped = true,
		TextTransparency = v5(0),
		TextSize = textSize,
		TextScaled = false,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		[React.Change.AbsoluteSize] = function(p)
			v2(p.AbsoluteSize.Y)
		end
	}, {
		stroke = createElement("UIStroke", { Thickness = 2, Color = lerped, Transparency = v5(0.5) })
	})
	return createElement("Frame", joined, { content = createElement("Frame", v6, v7) })
end)

local v2 = memo(function(props)
	local children = {}

	for k, v2 in props.data or {} do
		children[v2.id] = createElement(v, {
			text = v2.text,
			icon = v2.icon,
			color = v2.color,
			native = { LayoutOrder = k }
		})
	end

	return createElement("Frame", {
		Position = props.position or UDim2.fromScale(0.5, 0.25),
		Size = props.size or UDim2.new(1, 0, 0, 24),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = props.zIndex or 1,
		LayoutOrder = props.layoutOrder or 1
	}, {
		listLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			ItemLineAlignment = Enum.ItemLineAlignment.Center
		}),
		dynamicList = createElement(ReactFlow.DynamicList, nil, children)
	})
end)

return memo(function(props)
	local state, setState = useState({})
	local onNotify = props.onNotify

	local v3 = useCallback(function(p)
		setState(function(items)
			for _, item in items do
				if item.id == p.id then
					return items
				end
			end

			local clone = table.clone(items)
			table.insert(clone, p)

			while #clone > 5 do
				table.remove(clone, 1)
			end

			return clone
		end)
	end, {})

	local v4 = useCallback(function(p: number)
		setState(function(p2)
			local clone = table.clone(p2)
			local flag = false

			for i = #clone, 1, -1 do
				if clone[i].id == p then
					table.remove(clone, i)
					flag = true
					break
				end
			end

			return if flag then clone else p2
		end)
	end, {})

	useEffect(function()
		local connection = onNotify:Connect(function(data)
			local v5 = {
				id = HttpService:GenerateGUID(false),
				text = data.text,
				timeout = data.timeout,
				icon = data.icon,
				color = data.color
			}

			v3(v5)

			task.delay(v5.timeout or 5, function()
				v4(v5.id)
			end)
		end)

		return function()
			connection:Disconnect()
		end
	end, { onNotify })

	return createElement(v2, {
		size = props.size,
		position = props.position,
		anchorPoint = props.anchorPoint,
		zIndex = props.zIndex,
		layoutOrder = props.layoutOrder,
		data = state
	})
end)