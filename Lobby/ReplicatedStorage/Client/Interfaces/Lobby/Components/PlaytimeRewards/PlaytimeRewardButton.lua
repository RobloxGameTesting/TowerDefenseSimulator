local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local v = {
	LowTierChest = "rbxassetid://125938892764417",
	MidTierChest = "rbxassetid://98559647268239",
	HighTierChest = "rbxassetid://111323161026530"
}

local function RewardButton(props)
	local claimed = props.claimed or false

	local state, setState = React.useState(false)
	local scale, v2 = useSpring(1, 0.6, 40, true)
	local v3 = useSound("Click")

	local state2, setState2 = React.useState(0)
	local v4 = math.floor(state2 / 3600)
	local v5 = math.floor(state2 / 60) % 60
	local v6 = state2 % 60
	local color

	if claimed or state2 > 0 then
		color = Color3.fromRGB(91, 91, 91)
	else
		color = Color3.fromRGB(62, 244, 69)
	end

	local image = (claimed or state2 > 0) and "rbxassetid://110599038290825" or "rbxassetid://128572678780377"
	React.useEffect(function()
		setState2((props.playtimeRequirement or 0) - (props.playtime or 0))
	end, { props.playtime, props.playtimeRequirement })

	local text = React.useMemo(function()
		if claimed then
			return "CLAIMED"
		end

		if state2 <= 0 then
			return "CLAIM"
		end

		if v4 == 0 then
			return string.format("%d:%02d", v5, v6)
		end

		return string.format("%d:%02d:%02d", v4, v5, v6)
	end, { claimed, state2, v4, v5, v6 })

	React.useEffect(function()
		if state then
			v2(1.15)
		else
			v2(1)
		end
	end, { state })

	local createElement = React.createElement
	local v7 = {
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder
	}

	local createElement2 = React.createElement
	local v8 = {
		AnchorPoint = Vector2.new(0, 0),
		Size = UDim2.fromScale(0.986, 0.73),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0, 0)
	}
	local children2 = {
		ItemImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.8, 0.8),
			BackgroundTransparency = 1,
			Image = v[props.crateName],
			ZIndex = 2
		}),
		Info = React.createElement("ImageButton", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(0.98, 0.25),
			Size = UDim2.fromScale(0.23, 0.23),
			BackgroundTransparency = 1,
			Image = "rbxassetid://90617279757585",
			ZIndex = 5,
			[React.Event.Activated] = function()
				props.onInfoClicked(props.LayoutOrder)
			end
		}, {
			UIAspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		}),
		QuantityLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.fromScale(0.98, 0.98),
			Size = UDim2.fromScale(0.2, 0.2),
			BackgroundTransparency = 1,
			Text = `x{props.quantity}`,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			TextStrokeTransparency = 0.5,
			ZIndex = 3
		}, {
			UIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(0, 0, 0),
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 1.5
			}),
			UIAspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		}),
		BG = 0,
		LockedOverlay = 0,
		HoverInputSink = 0
	}

	local createElement3 = React.createElement
	local v9 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1.596, 1.614),
		BackgroundTransparency = 1,
		Image = "rbxassetid://85205412837336",
		ImageColor3 = 0
	}
	local imageColor

	if props.claimed or state2 > 0 then
		imageColor = Color3.fromRGB(120, 120, 120)
	else
		imageColor = Color3.fromRGB(179, 255, 116)
	end

	v9.ImageColor3 = imageColor
	children2.BG = createElement3("ImageLabel", v9)
	local lockedOverlay

	if claimed or state2 > 0 then
		local createElement4 = React.createElement
		local v10 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1.01, 1.01),
			ZIndex = 4
		}

		local v11 = {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.075, 0) }),
			ImageLabel = 0
		}

		local createElement5 = React.createElement
		local v12 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = 0,
			BackgroundTransparency = 1,
			Image = 0,
			ImageColor3 = 0,
			Visible = 0
		}
		local size

		if claimed then
			size = UDim2.fromScale(0.711, 0.711)
		else
			size = UDim2.fromScale(0.4, 0.4)
		end

		v12.Size = size

		v12.Image = claimed and "rbxassetid://119365628513374" or "rbxassetid://1197061307"
		local imageColor2

		if claimed then
			imageColor2 = Color3.fromRGB(42, 255, 97)
		else
			imageColor2 = Color3.fromRGB(255, 255, 255)
		end

		v12.ImageColor3 = imageColor2

		v12.Visible = claimed or state2 > 0
		v11.ImageLabel = createElement5("ImageLabel", v12, {
			UIAspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		})
		lockedOverlay = createElement4("Frame", v10, v11)
	end

	children2.LockedOverlay = lockedOverlay

	children2.HoverInputSink = React.createElement("TextButton", {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		Text = "",
		BackgroundTransparency = 1,
		[React.Event.MouseEnter] = function()
			props.onInfoClicked(props.LayoutOrder)
		end,
		[React.Event.MouseLeave] = function()
			props.onInfoClicked(props.LayoutOrder)
		end
	})
	local children = {
		Item = createElement2("Frame", v8, children2),
		UIAspectRatio = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 0.73,
			DominantAxis = Enum.DominantAxis.Width,
			AspectType = Enum.AspectType.FitWithinMaxSize
		}),
		ClaimButton = 0
	}

	local createElement4 = React.createElement
	local v10 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.9),
		Size = UDim2.fromScale(1, 0.195),
		BackgroundTransparency = 1,
		TextTransparency = 1,
		[React.Event.Activated] = function()
			if claimed or state2 > 0 then
				return
			end

			v2(0.85)
			v3()

			if props.onClick then
				task.spawn(props.onClick, props.LayoutOrder)
			end

			task.delay(0.03, function()
				v2(1.1)
			end)
		end,
		[React.Event.MouseEnter] = function()
			if claimed or state2 > 0 then
				return
			end

			setState(true)
		end,
		[React.Event.MouseLeave] = function()
			setState(false)
		end
	}
	local children3 = {
		BG = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			Image = image
		}),
		TextLabel = 0,
		uIScale = 0
	}

	local createElement5 = React.createElement
	local v11 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.7, 0.7),
		Text = text,
		FontFace = Font.fromName("Montserrat", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
		TextColor3 = 0,
		TextScaled = true,
		TextStrokeTransparency = 0,
		BackgroundTransparency = 1,
		ZIndex = 3
	}
	local textColor

	if claimed or state2 > 0 then
		textColor = Color3.fromRGB(212, 212, 212)
	else
		textColor = Color3.fromRGB(255, 255, 255)
	end

	v11.TextColor3 = textColor

	v11.TextStrokeTransparency = (claimed or state2 > 0) and 1 or 0.5
	local uiStroke

	if (claimed or state2 > 0) == false then
		uiStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(0, 0, 0),
			ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
			Thickness = 1.5
		})
	end

	children3.TextLabel = createElement5("TextLabel", v11, { UIStroke = uiStroke })

	children3.uIScale = React.createElement("UIScale", { Scale = scale })
	children.ClaimButton = createElement4("TextButton", v10, children3)
	return createElement("Frame", v7, children)
end

return React.memo(RewardButton)