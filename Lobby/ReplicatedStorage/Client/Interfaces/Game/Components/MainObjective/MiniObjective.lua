local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Components = ReplicatedStorage.Client.Interfaces.Components
local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useMediaQuery = require(Hooks.useMediaQuery)
local useTransparencyModifier = require(Hooks.useTransparencyModifier)

local ImageLabel = require(Components.ImageLabel)

local Tween = ReactFlow.Tween
local useSpring = ReactFlow.useSpring
local useAnimation = ReactFlow.useAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local createElement = React.createElement
local joinBindings = React.joinBindings
local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local function MiniObjective(props)
	local visible = props.Visible ~= false

	local v = props.icon
	local text = props.text
	local v2 = useRef()

	local v3 = useMediaQuery("large", true)

	local state, setState = useState(text)
	local v4, v5 = useSpring({ damper = 0.5, speed = 15, start = 0, target = 0 })

	local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Sine)
	local v6, v7 = useGroupAnimation({
		enabled = useAnimation({
			transparency = Tween({ target = 0, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 0.5), info = tweenInfo })
		}),
		disabled = useAnimation({
			transparency = Tween({ target = 1, info = tweenInfo }),
			position = Tween({ target = UDim2.fromScale(0.5, 1), info = tweenInfo })
		})
	}, { transparency = 1, position = UDim2.fromScale(0.5, 1) })

	local v8 = useTransparencyModifier(v6.transparency)

	useEffect(function()
		if text then
			setState(text)
		end
	end, { text })

	useEffect(function()
		local current = v2.current
		v2.current = text

		if current == nil then
			return
		end

		v5({ force = 10 })
	end, { state })

	useEffect(function()
		v7(visible and "enabled" or "disabled")
	end, { visible })

	local v9 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0),
		Position = props.Position or v3:map(function(p)
			return UDim2.fromScale(0.5, p and 0.05 or 0)
		end),
		Size = props.Size or v3:map(function(p)
			return p and UDim2.fromScale(0.219, 0.0311) or UDim2.fromScale(0.438, 0.0622)
		end),
		BackgroundTransparency = 1
	}

	local v10 = {
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", { AspectRatio = 12 }),
		content = 0
	}

	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Position = v6.position,
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = v8(0.5),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0
	}

	local children = {
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0.25),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(0.8, 0.25),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		contents = 0,
		uIStroke1 = 0
	}

	local v12 = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = joinBindings({ v4, v6.position }):map(function(list)
			local item = list[1]
			local item2 = list[2]

			return UDim2.fromScale(0.5, 0.5 - item) + UDim2.fromScale(0, item2.Y.Scale * 2 - 1)
		end)
	}

	local v13 = {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0.02, 0),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		imageLabel = 0,
		textLabel = 0
	}

	if v then
		local v14 = {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = 0,
			ImageTransparency = 0,
			Size = 0
		}

		v = typeof(v) == "number" and `rbxassetid://{v}` or v
		v14.Image = v
		v14.ImageTransparency = v6.transparency
		v14.Size = UDim2.fromScale(0.08, 1)
		v = createElement(ImageLabel, v14, {
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
		})
	end

	v13.imageLabel = v

	v13.textLabel = createElement("TextLabel", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		LayoutOrder = 1,
		Size = UDim2.fromScale(0.378, 0.6),
		Text = state,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextTransparency = v6.transparency,
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		RichText = true
	}, {
		uIStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(4, 4, 4),
			Thickness = 2,
			Transparency = v8(0.25)
		})
	})
	children.contents = createElement("Frame", v12, v13)

	children.uIStroke1 = createElement(
		"UIStroke",
		{ Color = Color3.fromRGB(20, 20, 20), Transparency = v6.transparency },
		{
			uIGradient1 = createElement("UIGradient", {
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(0.5, 0),
					NumberSequenceKeypoint.new(0.8, 0.25),
					NumberSequenceKeypoint.new(1, 1)
				})
			})
		}
	)
	v10.content = createElement("Frame", v11, children)
	return createElement("Frame", v9, v10)
end

return React.memo(MiniObjective)