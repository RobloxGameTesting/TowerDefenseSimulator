local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components

local IconButton = require(Components.IconButton)
local ImageLabel = require(Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)

local Tween = ReactFlow.Tween
local useGroupAnimation = ReactFlow.useGroupAnimation
local useAnimation = ReactFlow.useAnimation

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function map(p: number, p2: number, p3: number, p4: number, p5: number) -- 5 equivalent calls inferred from this helper
	return (p - p2) / (p3 - p2) * (p5 - p4) + p4
end

local function formatTime(elapsedSeconds: number) -- 1 equivalent call inferred from this helper
	local v = math.floor(elapsedSeconds / 60)
	local v2 = elapsedSeconds % 60

	return string.format("%02d:%02d", v, v2)
end

return function(props)
	local visible = props.visible ~= false
	local canCancel = props.canCancel ~= false
	local elapsedSeconds = props.elapsedSeconds or 0
	local showElapsedTime = props.showElapsedTime ~= false
	local animateStatusDots = props.animateStatusDots == true
	local playerCountText = props.playerCountText or "0/2 Players"
	local text = props.statusText or "Searching for players"
	local state, setState = useState(3)

	if animateStatusDots then
		text = `{text:gsub("%.+$", "")}{string.rep(".", state)}`
	end

	local v, v2 = useGroupAnimation({
		enable = useAnimation({
			transparency = Tween({ target = 0, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = TweenInfo.new(0.2) })
		}),
		disable = useAnimation({
			transparency = Tween({ target = 1, info = TweenInfo.new(0.2) }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.6), info = TweenInfo.new(0.2) })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 0.6) })

	useEffect(function()
		v2(visible and "enable" or "disable")
	end, { visible })

	useEffect(function()
		if not (visible and animateStatusDots) then
			setState(3)
			return
		end

		local flag = true
		local total = 3
		local v3 = -1
		setState(total)

		local thread = task.spawn(function()
			while flag do
				task.wait(0.45)

				total += v3

				if total <= 1 then
					total = 1
					v3 = 1
				elseif total >= 3 then
					total = 3
					v3 = -1
				end

				setState(total)
			end
		end)

		return function()
			flag = false
			task.cancel(thread)
		end
	end, { animateStatusDots, visible })

	local v3 = {
		AnchorPoint = props.anchorPoint or Vector2.new(0.5, 0),
		BackgroundTransparency = v.transparency:map(function(p)
			return map(p, 0, 1, 0.2, 1) -- inferred equivalent call
		end),
		BackgroundColor3 = Color3.fromRGB(48, 48, 48),
		Size = props.size or UDim2.fromScale(0.291, 0.066),
		Position = props.position or UDim2.new(0.5, 0, 0, 20)
	}
	local children = {
		corner = createElement("UICorner"),
		gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(38, 38, 38))
			}),
			Rotation = 90
		}),
		sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 100) }),
		aspectRadio = createElement("UIAspectRatioConstraint", {
			AspectRatio = 7,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Height
		}),
		closeButton = 0,
		dropShadow = 0,
		icon = 0,
		playerCount = 0,
		status = 0,
		elaspedTime = 0
	}
	local closeButton

	if canCancel then
		closeButton = createElement(IconButton, {
			AnchorPoint = Vector2.new(1, 0.5),
			FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
			Position = UDim2.fromScale(0.962, 0.5),
			Size = UDim2.fromScale(0.925, 0.5),
			Color = Color3.fromRGB(255, 60, 60),
			Transparency = v.transparency,
			Clicked = props.onCancel
		}, {
			aspectRatio = createElement("UIAspectRatioConstraint")
		})
	end

	children.closeButton = closeButton

	children.dropShadow = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Image = "rbxassetid://9239716855",
		ImageTransparency = v.transparency:map(function(p)
			return map(p, 0, 1, 0.2, 1) -- inferred equivalent call
		end),
		Position = UDim2.fromScale(0.5, 0.5),
		ScaleType = Enum.ScaleType.Slice,
		Size = UDim2.new(1, 14, 1, 14),
		SliceCenter = Rect.new(14, 14, 64, 24),
		ZIndex = -1
	})

	children.icon = createElement(ImageLabel, {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Image = "rbxassetid://6035202013",
		ImageTransparency = v.transparency,
		Position = UDim2.fromScale(0.03, 0.5),
		Size = UDim2.fromScale(0.7, 0.7),
		SizeConstraint = Enum.SizeConstraint.RelativeYY
	})

	children.playerCount = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		LayoutOrder = 1,
		Position = UDim2.fromScale(0.15, 0.65),
		Size = UDim2.fromScale(0.25, 0.3),
		Text = playerCountText,
		TextColor3 = Color3.fromRGB(157, 181, 204),
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = v.transparency,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 4,
		StrokeTransparency = v.transparency:map(function(p)
			return map(p, 0, 1, 0.6, 1) -- inferred equivalent call
		end),
		FontWeight = "SemiBold"
	})

	children.status = createElement(TextLabel, {
		LayoutOrder = 1,
		AnchorPoint = Vector2.zero,
		Position = UDim2.fromScale(0.15, 0.08),
		Size = UDim2.fromScale(0.45, 0.4),
		Text = text,
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = v.transparency,
		FontWeight = "Bold",
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 4,
		StrokeTransparency = v.transparency:map(function(p)
			return map(p, 0, 1, 0.6, 1) -- inferred equivalent call
		end)
	})

	children.elaspedTime = createElement(TextLabel, {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Font = "RobotoMono",
		FontWeight = "Bold",
		LayoutOrder = 1,
		Position = UDim2.fromScale(0.65, 0.5),
		Size = UDim2.fromScale(0.2, 0.5),
		Text = formatTime(elapsedSeconds), -- inferred equivalent call
		TextColor3 = Color3.fromRGB(238, 238, 238),
		TextScaled = true,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTransparency = v.transparency,
		Visible = showElapsedTime,
		StrokeColor = Color3.new(0, 0, 0),
		StrokeThickness = 4,
		StrokeTransparency = v.transparency:map(function(p)
			return map(p, 0, 1, 0.6, 1) -- inferred equivalent call
		end)
	})
	return createElement("Frame", v3, children)
end