local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local RewardInfo = require(script.Parent.RewardInfo)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useBinding = React.useBinding
local useRef = React.useRef
local useEffect = React.useEffect

local function withDisabled(flag: boolean, fn) -- 4 equivalent calls inferred from this helper
	return function()
		if flag then
			return
		end

		return fn()
	end
end

local function MatchmakingMap(props)
	local visible2 = props.locked == true or props.disabled == true
	local visible = props.Visible ~= false
	local icon = props.icon or 17524202802
	local clicked = props.clicked
	local index = props.index or props.LayoutOrder or 1

	local ref = useRef()

	local v = useSound("Click")

	local v2, v3 = useBinding(false)

	local v4, v5 = useTween(0, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), true, true)
	local mapped = v4:map(function(p)
		return 1 - p
	end)

	local scale, v6 = useSpring(1, 0.5, 20, true)
	local thickness, v7 = useSpring(2, 0.5, 20, true)
	local color, v8 = useTween(Color3.fromRGB(145, 145, 145), TweenInfo.new(0.2, Enum.EasingStyle.Quad), true, true)

	useEffect(function()
		local thread = task.delay(0.05 * (index - 1), function()
			v5(visible and 1 or 0)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { index, visible })

	local v9 = {
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Size = props.Size or UDim2.fromScale(0.45, 0.45),
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
		ZIndex = v2:map(function(p): number
			return if p then 2 else 1
		end)
	}

	local v10 = {
		rewardInfo = props.rewardInfo and createElement(RewardInfo, {
			rewardInfo = props.rewardInfo,
			size = UDim2.fromScale(1, 1)
		}),
		uiAspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		content = 0
	}

	local v11 = {
		["Size"] = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Selectable = true,
		Text = "",
		ref = ref,
		Position = mapped:map(function(p)
			return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 100 * p)
		end)
	}

	local function fn()
		v6(0.99)
		v7(4)
	end

	v11[React.Event.MouseButton1Down] = withDisabled(visible2, fn) -- inferred equivalent call

	local function fn2()
		v6(v2:getValue() and 1.05 or 1)
		v7(2)
		v()

		if clicked then
			clicked()
		end
	end

	v11[React.Event.MouseButton1Up] = withDisabled(visible2, fn2) -- inferred equivalent call

	local function fn3()
		v6(1.05)
		v8(Color3.fromRGB(255, 255, 255))
		v3(true)
	end

	v11[React.Event.MouseEnter] = withDisabled(visible2, fn3) -- inferred equivalent call

	local function fn4()
		v6(1)
		v8(Color3.fromRGB(145, 145, 145))
		v3(false)
	end

	v11[React.Event.MouseLeave] = withDisabled(visible2, fn4) -- inferred equivalent call

	local children = {
		scale = createElement("UIScale", { Scale = scale }),
		innerContent = 0,
		title = 0,
		locked = 0,
		dropShadow = 0
	}

	local v12 = {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ClipsDescendants = true,
		BackgroundTransparency = 1
	}

	color = visible2 and Color3.fromRGB(59, 59, 59) or color
	children.innerContent = createElement("CanvasGroup", v12, {
		uIStroke = createElement("UIStroke", {
			Color = color,
			Thickness = thickness,
			Transparency = mapped
		}),
		uICorner = createElement("UICorner"),
		background = createElement("ImageLabel", {
			Size = UDim2.fromScale(1.2, 1.2),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = typeof(icon) == "string" and icon or `rbxassetid://{icon}`,
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Crop,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Selectable = false,
			ZIndex = 1,
			Position = UDim2.fromScale(0.5, 0.5)
		})
	})

	children.title = createElement("TextLabel", {
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.ExtraBold,
			Enum.FontStyle.Normal
		),
		Text = props.title or "",
		TextTransparency = mapped,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Bottom,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5
	}, {
		stroke = createElement(
			"UIStroke",
			{ Color = Color3.fromRGB(0, 0, 0), Thickness = 4, Transparency = mapped },
			{}
		),
		constraint = createElement("UITextSizeConstraint", { MaxTextSize = 25 }),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.05, 0),
			PaddingLeft = UDim.new(0.05, 0),
			PaddingRight = UDim.new(0.05, 0),
			PaddingTop = UDim.new(0.1, 0)
		})
	})

	children.locked = createElement("Frame", {
		Visible = visible2,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = v4:map(function(p)
			return 1 - 0.7 * p
		end),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		ZIndex = 10
	}, {
		uICorner = createElement("UICorner"),
		icon = createElement("ImageLabel", {
			Image = Icons.Locked,
			ImageTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.4),
			Size = UDim2.fromScale(0.4, 0.4)
		}),
		text = createElement("TextLabel", {
			Text = props.lockedText or props.disabledText or "Locked",
			TextTransparency = mapped,
			AnchorPoint = Vector2.new(0.5, 0.4),
			Position = UDim2.fromScale(0.5, 0.7),
			Size = UDim2.fromScale(1, 0.1),
			BackgroundTransparency = 1,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true
		}, {
			stroke = createElement(
				"UIStroke",
				{ Color = Color3.fromRGB(0, 0, 0), Thickness = 4, Transparency = mapped },
				{}
			)
		})
	})

	children.dropShadow = createElement("ImageLabel", {
		Image = "rbxassetid://9239716855",
		ImageTransparency = v4:map(function(p)
			return 1 - 0.8 * p
		end),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(14, 14, 64, 24),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 14, 1, 14),
		ZIndex = -1
	})
	v10.content = createElement("TextButton", v11, children)
	return createElement("Frame", v9, v10)
end

return MatchmakingMap