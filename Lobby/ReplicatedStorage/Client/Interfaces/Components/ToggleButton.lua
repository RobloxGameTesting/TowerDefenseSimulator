local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState
local useBinding = React.useBinding

local color = Color3.fromRGB(109, 243, 72)

local color2 = Color3.fromRGB(239, 35, 35)
local color3 = Color3.fromRGB(150, 150, 150)

local function darken(p, p2)
	return p:Lerp(Color3.new(0, 0, 0), p2)
end

local function ToggleButton(props)
	local clicked = props.Clicked or function() end
	local anchorPoint = props.AnchorPoint or Vector2.new(1, 0)
	local position = props.Position or UDim2.fromScale(1, 0)
	local size = props.Size or UDim2.new(0, 80, 1, 0)

	local switchProps = props.SwitchProps or {}
	local iconPosition = switchProps.IconPosition or UDim2.fromScale(0.5, 0.35)
	local hideText = switchProps.HideText or false

	local v = useSound("Click")

	local v2 = useScale(1)
	local state, setState = useState(color)

	local v3, v4 = useBinding("12289763206")
	local text, v5 = useBinding("Enabled")

	local v6, v7 = useBinding(false)
	local v8, v9 = useBinding(false)

	local v10, v11 = useSpring(1, 0.6, 40, true)

	local imageColor, v12 = useTween(state, TweenInfo.new(0.1, Enum.EasingStyle.Sine), nil, true)

	useEffect(function()
		if props.Enabled then
			v5("Enabled")
			v4("12289762618")
		else
			v5("Disabled")
			v4("12289763206")
		end
	end, { props.Enabled })

	useEffect(function()
		if props.Disabled then
			setState(color3)
		elseif props.Enabled then
			setState(color)
		else
			setState(color2)
		end
	end, { props.Disabled, props.Enabled })

	useEffect(function()
		v12(state)
	end, { state })

	local v13 = {
		Text = "",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		AnchorPoint = anchorPoint,
		Position = position,
		Size = size
	}

	local v14 = {
		Image = "rbxassetid://12338367942",
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(0, 6, 58, 58),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.fromScale(1, 1),
		ImageColor3 = imageColor,
		[React.Event.MouseButton1Down] = function()
			v11(1 - 0.1 * v2)
			v9(true)
		end,
		[React.Event.MouseButton1Up] = function()
			local value = v8:getValue()

			if v6 then
				v11(1 + 0.1 * v2)
			else
				v11(1)
			end

			v9(false)
			v()

			if not props.Disabled and value then
				clicked()
			end
		end,
		[React.Event.MouseEnter] = function()
			v11(1 + 0.1 * v2)
			v7(true)
		end,
		[React.Event.MouseLeave] = function()
			v11(1)
			v7(false)
		end
	}

	local v15 = {
		Image = v3:map(function(p)
			return `rbxassetid://{p}`
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		ImageColor3 = 0,
		BackgroundColor3 = 0,
		BackgroundTransparency = 1,
		Position = 0,
		Size = 0
	}
	local imageColor2

	if props.Disabled then
		imageColor2 = Color3.new(0.8, 0.8, 0.8)
	else
		imageColor2 = Color3.fromRGB(255, 255, 255)
	end

	v15.ImageColor3 = imageColor2

	v15.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

	v15.Position = iconPosition
	v15.Size = v10:map(function(p)
		return UDim2.fromOffset(40 * p, 40 * p)
	end)
	return createElement("TextButton", v13, {
		imageButton = createElement("ImageButton", v14, {
			contentImage = createElement("ImageLabel", v15),
			contentText = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = text,
				TextColor3 = imageColor:map(function(p)
					return darken(p, 0.5)
				end),
				TextSize = v10:map(function(p)
					return 16 * p
				end),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.975),
				Size = UDim2.fromScale(0.9, 0.4),
				Visible = not hideText
			})
		})
	})
end

return ToggleButton