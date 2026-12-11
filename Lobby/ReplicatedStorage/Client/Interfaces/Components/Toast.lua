local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local ImageLabel = require(Components.ImageLabel)

local memo = React.memo
local createElement = React.createElement
local useRef = React.useRef
local useEffect = React.useEffect
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local Tween = ReactFlow.Tween

return (memo(function(props)
	local image = props.icon or 17524544403
	local duration = props.duration or 5
	local v = useRef(props.onLeave)
	v.current = props.onLeave

	local v2, v3 = useGroupAnimation({
		enabled = useAnimation({
			position = Tween({
				info = TweenInfo.new(0.6, Enum.EasingStyle.Cubic),
				target = UDim2.new(0, 2, 0, 2)
			})
		}),
		disabled = useAnimation({
			position = Tween({
				info = TweenInfo.new(0.6, Enum.EasingStyle.Cubic),
				target = UDim2.new(1, 0, 0, 2)
			})
		})
	}, { position = UDim2.new(1, 0, 0, 2) })

	useEffect(function()
		v3("enabled")

		if duration <= -1 then
			return
		end

		local thread = task.delay(duration, function()
			v3("disabled")
			task.wait(0.6)

			if v.current then
				v.current()
			end
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	local v4 = {
		Size = props.size or UDim2.fromScale(1, 1),
		Position = props.position or UDim2.fromScale(0.5, 0.5),
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0.5),
		LayoutOrder = props.layoutOrder or 1,
		BackgroundTransparency = 1,
		ClipsDescendants = true
	}

	local v5 = {
		uiAspectRatio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 6,
			DominantAxis = Enum.DominantAxis.Height
		}),
		content = 0
	}

	local v6 = {
		Size = UDim2.new(1, -4, 1, -4),
		Position = v2.position,
		BorderSizePixel = 0,
		BackgroundTransparency = 0.5,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	}
	local v7 = {
		stroke = createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 1,
			Transparency = 0.8,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		}),
		icon = 0,
		textContainer = 0
	}

	local v8 = {
		Size = UDim2.fromScale(0.12, 0.8),
		Position = UDim2.fromScale(0.018, 0.5),
		AnchorPoint = Vector2.new(0, 0.5),
		Image = 0,
		ScaleType = 0,
		ImageColor3 = 0,
		ImageTransparency = 0,
		BackgroundTransparency = 1
	}

	image = typeof(image) == "number" and `rbxassetid://{image}` or image
	v8.Image = image

	v8.ScaleType = Enum.ScaleType.Fit
	v8.ImageColor3 = Color3.fromRGB(255, 255, 255)
	v7.icon = createElement(ImageLabel, v8)

	v7.textContainer = createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.16, 0),
		Size = UDim2.fromScale(0.82, 1)
	}, {
		list = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 4),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		title = createElement("TextLabel", {
			Size = UDim2.fromScale(0.82, 0.25),
			AnchorPoint = Vector2.new(0, 0),
			LayoutOrder = 0,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 18,
			TextTransparency = 0,
			BackgroundTransparency = 1
		}),
		description = createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 1,
			Size = UDim2.fromScale(0.82, 0),
			AnchorPoint = Vector2.new(0, 0),
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			),
			Text = props.description,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 14,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.SplitWord,
			TextTransparency = 0,
			BackgroundTransparency = 1
		}, {
			sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 40) })
		})
	})
	v5.content = createElement("Frame", v6, v7)
	return createElement("Frame", v4, v5)
end))