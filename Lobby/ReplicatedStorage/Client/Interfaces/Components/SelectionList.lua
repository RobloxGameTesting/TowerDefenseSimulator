local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local Event = React.Event

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local color = Color3.fromRGB(37, 37, 37)
local color2 = Color3.fromRGB(134, 182, 255)
local color3 = Color3.fromRGB(85, 170, 255)
local color4 = Color3.fromRGB(56, 56, 56)

local tweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)

local function DropDownItem(props)
	local text = props.Value or ""
	local selected = props.Selected == true
	local highlight = props.Highlight == true
	local disabled = props.Disabled == true

	local v = useSound("Click")
	local v2, v3 = useSpring(1, 0.6, 40, true)
	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local v4 = useScale(1)
	local v5

	if disabled then
		v5 = color
	else
		v5 = if selected then color3 else color4
	end

	local textColor

	if disabled then
		textColor = Color3.fromRGB(85, 85, 85)
	elseif highlight and not selected then
		textColor = color2
	else
		textColor = Color3.fromRGB(255, 255, 255)
	end

	local backgroundColor, v6 = useTween(v5, tweenInfo, nil, true)

	React.useEffect(function()
		v6(v5)
	end, { v5 })

	return createElement("TextButton", {
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			selected and Enum.FontWeight.Heavy or Enum.FontWeight.Bold,
			Enum.FontStyle.Normal
		),
		Text = text,
		TextColor3 = textColor,
		AutoButtonColor = not disabled,
		TextSize = v2:map(function(p)
			return (math.round(22 * p))
		end),
		BackgroundColor3 = backgroundColor,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder or 1,
		Size = UDim2.new(1, 0, 0, 32),
		[Event.MouseButton1Down] = function()
			v3(1 - 0.1 * v4)
			setState2(true)
		end,
		[Event.MouseButton1Up] = function()
			v3(state and 1 + 0.1 * v4 or 1)
			setState2(false)
			v()

			if state2 and props.Clicked then
				props.Clicked()
			end
		end,
		[Event.MouseEnter] = function()
			v3(1 + 0.1 * v4)
			setState(true)
		end,
		[Event.MouseLeave] = function()
			v3(1)
			setState(false)
		end
	}, {
		textStroke = createElement("UIStroke", {
			Color = Color3.fromRGB(38, 38, 38),
			Thickness = 2,
			Transparency = 0.5
		})
	})
end

return function(props)
	local disabled = props.Disabled or {}
	local highlight = props.Highlight or {}
	local values = props.Values or {}
	local selected = props.Selected

	local children = {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	}

	local v = math.max(#values * 40 - 8, 0)
	local v2 = math.min(v, 272)
	local v3 = v2 < v

	if v3 then
		children.uIPadding = createElement("UIPadding", { PaddingRight = UDim.new(0, 8) })
	end

	for k, value in values do
		local disabled2 = table.find(disabled, value) ~= nil
		local highlight2 = table.find(highlight, value) ~= nil

		children[value] = createElement(DropDownItem, {
			Value = value,
			LayoutOrder = k,
			Selected = value == selected,
			Highlight = highlight2,
			Disabled = disabled2,
			Clicked = function()
				if disabled2 then
					return
				end

				if props.Clicked then
					props.Clicked(value)
				end
			end
		})
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = 0.2,
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		Position = props.Position or UDim2.fromScale(0.84, 0.948),
		Size = props.Size or UDim2.fromOffset(224, 0)
	}, {
		uiScale = createElement("UIScale", { Scale = useScale(1.5) }),
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		}),
		uIStroke = createElement("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Color = Color3.fromRGB(157, 157, 157),
			LineJoinMode = Enum.LineJoinMode.Bevel,
			Thickness = 2
		}),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
			PaddingTop = UDim.new(0, 8)
		}),
		title = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Heavy,
				Enum.FontStyle.Normal
			),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 16,
			TextStrokeTransparency = 0,
			TextWrapped = true,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			LayoutOrder = -1,
			Size = UDim2.fromOffset(200, 20)
		}),
		list = createElement("ScrollingFrame", {
			Active = v3,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			BottomImage = "",
			CanvasSize = UDim2.fromOffset(0, v),
			LayoutOrder = 0,
			MidImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
			ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
			ScrollBarThickness = v3 and 4 or 0,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = v3,
			Size = UDim2.new(1, 0, 0, v2),
			TopImage = ""
		}, children)
	})
end