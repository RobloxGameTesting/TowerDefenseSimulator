local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useSpring = ReactFlow.useSpring

local function multiplyColor(color: Color3, p: number)
	local hsv, v, v2 = color:ToHSV()
	return Color3.fromHSV(hsv, v, v2 * p)
end

local function RadioButton(props)
	local state, setState = React.useState("idle")
	local v = props.disabled and "disabled" or state

	local color = Color3.fromRGB(84, 255, 84)
	local color2 = Color3.fromRGB(23, 107, 33)
	local color3 = Color3.fromRGB(255, 255, 255)
	local target

	if props.disabled then
		target = 0
	elseif v == "pressed" then
		target = 0.04
	else
		target = if v == "hover" then -0.02 else 0
	end

	local target2

	if props.disabled then
		target2 = 0.8
	elseif v == "pressed" then
		target2 = 0.8
	else
		target2 = if v == "hover" then 1.2 else 1
	end

	local v2, v3 = useSpring({ start = 0, damper = 0.8, speed = 80 })
	local v4, v5 = useSpring({ start = 1, damper = 1, speed = 80 })

	React.useEffect(function()
		v3({ target = target })
		v5({ target = target2 })

		if v == "disabled" then
			setState("idle")
		end
	end, { v })

	local mapped = v4:map(function(p)
		if props.disabled then
			return (Color3.fromRGB(200, 200, 200))
		end

		local hsv, v6, v7 = color:ToHSV()
		return (Color3.fromHSV(hsv, v6, v7 * p))
	end)

	local mapped2 = v4:map(function(_)
		if props.disabled then
			return (Color3.fromRGB(70, 70, 70))
		end

		local hsv, v6, v7 = color2:ToHSV()
		return (Color3.fromHSV(hsv, v6, v7 * 1))
	end)

	local mapped3 = v4:map(function(p)
		if props.disabled then
			return (Color3.fromRGB(200, 200, 200))
		end

		local hsv, v6, v7 = color3:ToHSV()
		return (Color3.fromHSV(hsv, v6, v7 * p))
	end)

	React.useEffect(function()
		if props.onStateChanged then
			props.onStateChanged(v)
		end
	end, { v })

	return React.createElement("ImageButton", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = props.Position or UDim2.fromScale(0.5, 0.7),
		ScaleType = Enum.ScaleType.Fit,
		Size = props.Size or UDim2.fromScale(0.4, 0.1),
		[React.Event.Activated] = props.onActivated,
		[React.Event.MouseEnter] = function()
			if not props.disabled then
				setState("hover")
			end
		end,
		[React.Event.MouseLeave] = function()
			if not props.disabled then
				setState(nil)
			end
		end,
		[React.Event.MouseButton1Down] = function()
			if not props.disabled then
				setState("pressed")
			end
		end,
		[React.Event.MouseButton1Up] = function()
			if not props.disabled then
				setState("hover")
			end
		end
	}, {
		scale = React.createElement("UIScale"),
		background = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.999,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Image = "rbxassetid://96843563037785",
			ImageColor3 = mapped,
			Position = v2:map(function(p)
				return UDim2.fromScale(0.5, 0.5 + p)
			end),
			Size = UDim2.fromScale(1.21, 1.68)
		}),
		content = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			Position = v2:map(function(p)
				return UDim2.fromScale(0, p)
			end),
			ZIndex = 2
		}, {
			text = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 0.999,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				LayoutOrder = 2,
				Position = UDim2.fromScale(0.5, 0.539),
				Size = UDim2.fromScale(0.799, 0.522),
				Text = "SEND",
				TextColor3 = mapped3,
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true
			}, {
				uIStroke = React.createElement("UIStroke", { Color = mapped2, Thickness = 4 })
			}),
			layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.01, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			})
		})
	})
end

return RadioButton