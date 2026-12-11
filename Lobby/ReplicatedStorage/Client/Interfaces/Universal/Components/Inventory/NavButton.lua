local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local ReactUtils = require(ReplicatedStorage.Shared.UI.ReactUtils)
local SpriteSheet = require(ReplicatedStorage.Client.Interfaces.Components.SpriteSheet)

local createElement = React.createElement
local memo = React.memo
local __subscribeToBinding = React.__subscribeToBinding
local useBinding = React.useBinding
local useBindings = ReactFlow.useBindings

local function NavButton(props)
	local v = props.size ~= nil
	local reducedMotion = props.reducedMotion == true
	local zIndex = props.zIndex or 1
	local v2 = 1.5 * (props.iconScale or 1)
	local highlightColor = props.highlightColor or Color3.fromRGB(0, 170, 255)
	local v3

	if ReactUtils.isBinding(props.enabled) then
		v3 = props.enabled:getValue()
	else
		v3 = props.enabled
	end

	local v4, v5 = useBinding(v3)

	local mapped = v4:map(function(p)
		if p then
			return (Color3.fromRGB(255, 255, 255))
		end

		return (Color3.fromRGB(156, 156, 156))
	end)

	local mapped2 = v4:map(function(p)
		if p then
			return highlightColor
		end

		return (Color3.fromRGB(156, 156, 156))
	end)

	local v6, v7 = ReactFlow.useSpring({ target = 1, start = 1, damper = 0.6, speed = 40 })

	local rotation, v8 = ReactFlow.useSpring({ target = 0, start = 0, damper = 0.6, speed = 40 })

	React.useEffect(function()
		if ReactUtils.isBinding(props.enabled) then
			v5(props.enabled:getValue())
			return __subscribeToBinding(props.enabled, v5)
		end

		v5(props.enabled)
	end, { props.enabled })

	useBindings(function(p)
		if p and not reducedMotion then
			v8({ force = 420, speed = 12 })
		else
			v8({ start = 0, target = 0, speed = 40 }, reducedMotion)
		end
	end, { v4 }, { reducedMotion })
	local anchorPoint

	if v then
		anchorPoint = Vector2.new(0.5, 0.5)
	else
		anchorPoint = Vector2.new(0, 0.5)
	end

	local v9 = {}
	v9.AnchorPoint = anchorPoint
	v9.BackgroundTransparency = 1
	v9.LayoutOrder = props.layoutOrder
	local position

	if v then
		position = UDim2.fromScale(0.5, 0.5)
	else
		position = UDim2.fromScale(0.142679, 0.5)
	end

	v9.Position = position

	v9.Size = props.size or UDim2.new(0, 70, 0.835821, 0)
	v9.Text = ""
	local automaticSize

	if v then
		automaticSize = Enum.AutomaticSize.None
	else
		automaticSize = Enum.AutomaticSize.X
	end

	v9.AutomaticSize = automaticSize
	v9.Selectable = true
	v9.Active = true
	v9.ZIndex = zIndex
	v9[React.Event.Activated] = function()
		props.onClick(props.title)
	end
	v9[React.Event.MouseButton1Down] = function()
		v7({ target = 0.95 }, reducedMotion)
	end
	v9[React.Event.MouseButton1Up] = function()
		v7({ target = 1.1 }, reducedMotion)
	end
	v9[React.Event.MouseEnter] = function()
		v7({ target = 1.1 }, reducedMotion)
	end
	v9[React.Event.MouseLeave] = function()
		v7({ target = 1 }, reducedMotion)
	end

	local v10 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.8, 0.8),
		Rotation = props.flipped and -90 or 0,
		ZIndex = zIndex
	}

	local children = {
		uIScale = createElement("UIScale", {
			Scale = v6:map(function(p)
				return p * (props.buttonSize or 1)
			end)
		}),
		aspectRatio = createElement("UIAspectRatioConstraint"),
		cornerRadius = createElement("UICorner", { CornerRadius = UDim.new(0.09375, 0) }),
		title = 0,
		icon = 0,
		glow = 0,
		highlight = 0
	}

	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Position = 0,
		Size = 0,
		Text = 0,
		TextColor3 = 0,
		TextScaled = 0,
		TextSize = 0,
		TextWrapped = 0,
		TextXAlignment = 0,
		TextYAlignment = 0,
		ZIndex = 0
	}
	local position2

	if props.wrapTitle then
		position2 = UDim2.fromScale(0.523834, 0.9)
	else
		position2 = UDim2.fromScale(0.523834, 0.985)
	end

	v11.Position = position2
	local size

	if props.wrapTitle then
		size = UDim2.fromScale(1.7, 2)
	else
		size = UDim2.fromScale(1.85521, 0.4)
	end

	v11.Size = size

	v11.Text = props.title
	v11.TextColor3 = Color3.new(1, 1, 1)
	v11.TextScaled = props.textSize == nil
	local textSize

	if props.wrapTitle and props.textSize then
		textSize = props.textSize * 0.9
	else
		textSize = props.textSize
	end

	v11.TextSize = textSize

	v11.TextWrapped = props.wrapTitle == true
	v11.TextXAlignment = Enum.TextXAlignment.Center
	v11.TextYAlignment = Enum.TextYAlignment.Center
	v11.ZIndex = zIndex + 2
	children.title = createElement("TextLabel", v11, {
		uIStroke = createElement("UIStroke", {
			LineJoinMode = Enum.LineJoinMode.Miter,
			Thickness = 2,
			Transparency = 0.5
		})
	})

	children.icon = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = props.icon,
		ImageColor3 = mapped,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(v2, v2),
		ZIndex = zIndex + 1
	})
	local glow

	if props.glow then
		glow = createElement(SpriteSheet, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(props.glow.scale or 1, props.glow.scale or 1),
			ZIndex = zIndex - 1,
			frameRate = props.glow.frameRate,
			sheets = props.glow.sheets
		})
	end

	children.glow = glow

	children.highlight = createElement("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://94123922287925",
		ImageColor3 = mapped2,
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Fit,
		Size = UDim2.fromScale(1.6, 1.6),
		ZIndex = not props.zIndex and -1 or zIndex,
		Rotation = rotation
	}, {
		aspectRatio = createElement("UIAspectRatioConstraint")
	})
	return createElement("TextButton", v9, {
		content = createElement("Frame", v10, children)
	})
end

return memo(NavButton)