local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
local useConfetti = require(ReplicatedStorage.Client.Interfaces.Hooks.useConfetti)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Event = React.Event

local v = {
	{
		Amount = 40,
		Direction = Vector2.new(-0.9, 0),
		Lifetime = 1,
		Force = 20,
		Radius = 5
	}
}

local function LoginReward(props)
	local color = props.color or Color3.fromRGB(255, 170, 0)
	local claimed = props.claimed == true
	local current = props.current == true
	local day = props.day
	local amount = props.amount
	local disabled = props.disabled
	local icon = props.icon
	local v2 = props.textColor

	local v3 = useScale(1)
	local v4, v5 = useSpring(1, 0.7, 30, true)

	local innerPosition = props.InnerPosition or useBinding(0)

	local v6 = useRef(claimed)
	local ref = useRef()
	local v7, v8 = useConfetti(v)

	if current then
		color = Color3.fromRGB(85, 255, 127)
	end

	if disabled or claimed then
		color = Color3.fromRGB(150, 150, 150)
		v2 = Color3.fromRGB(255, 255, 255)
	end

	useEffect(function()
		local current2 = v6.current
		v6.current = claimed

		if not (current and claimed and current2 == false) then
			return
		end

		v8()

		Sound("Obtain"):Play()
	end, { claimed })

	useEffect(function()
		if v7.current and ref.current then
			v7.current.Parent = ref.current
		end
	end, { v7, ref })

	local v9 = {
		Size = props.Size or UDim2.fromOffset(112, 112),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
		ref = ref
	}

	local v10 = {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ClipsDescendants = true
	}

	local v11 = {
		uIScale = createElement("UIScale", {
			Scale = v4:map(function(p)
				return (current and 1.15 or 1) * p
			end)
		}),
		content = 0
	}

	local v12 = {
		Text = "",
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.2,
		Selectable = false,
		Size = UDim2.new(1, -20, 1, -20),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = innerPosition:map(function(p)
			return UDim2.fromScale(0.5, 0.5 + p)
		end),
		[Event.MouseEnter] = function()
			v5(1 + 0.1 * v3)
		end,
		[Event.MouseLeave] = function()
			v5(1)
		end
	}

	if typeof(icon) == "number" then
		icon = `rbxassetid://{icon}`
	end

	local children = {
		icon = createElement("ImageLabel", {
			Image = icon,
			SliceCenter = Rect.new(16, 16, 16, 16),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0.5, 0, 0.5, 12),
			Size = UDim2.fromScale(0.7, 0.7)
		}, {
			ratio = createElement("UIAspectRatioConstraint"),
			value = amount and createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = `x{amount}`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(1, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(1.1, 0.92),
				Size = UDim2.fromScale(0, 0.23)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2 })
			})
		}),
		uIStroke = 0,
		textLabel = 0,
		light = 0,
		check = 0
	}

	local v13 = {
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = 0,
		LineJoinMode = 0,
		Thickness = 2
	}
	local color2

	if current then
		color2 = Color3.fromRGB(255, 255, 255) or color
	else
		color2 = color
	end

	v13.Color = color2
	v13.LineJoinMode = Enum.LineJoinMode.Bevel
	children.uIStroke = createElement("UIStroke", v13)

	children.textLabel = createElement("TextLabel", {
		FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.ExtraBold, Enum.FontStyle.Normal),
		Text = `Day {day}`,
		TextColor3 = v2 or Color3.fromRGB(0, 0, 0),
		TextSize = 22,
		TextWrapped = true,
		BackgroundColor3 = color,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 24)
	})

	children.light = createElement("ImageButton", {
		Image = "rbxassetid://13772117423",
		ImageColor3 = color,
		ImageTransparency = 0.3,
		Active = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Selectable = false,
		Size = UDim2.fromScale(1, 1),
		ZIndex = -1
	}, {
		uIGradient = createElement("UIGradient", {
			Rotation = -90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.222, 0.412),
				NumberSequenceKeypoint.new(0.579, 0.85),
				NumberSequenceKeypoint.new(1, 1)
			})
		})
	})

	children.check = createElement("ImageLabel", {
		Image = "rbxassetid://12289762618",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(0.5, 0, 0.5, 12),
		Size = UDim2.fromScale(0.5, 0.5),
		Visible = claimed,
		ZIndex = 4
	})
	v11.content = createElement("TextButton", v12, children)
	return createElement("Frame", v9, {
		content = createElement("Frame", v10, v11)
	})
end

return LoginReward