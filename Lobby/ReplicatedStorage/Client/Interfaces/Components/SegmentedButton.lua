local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef
local useState = React.useState
local Event = React.Event

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local function darken(color, p) -- 1 equivalent call inferred from this helper
	return color:Lerp(Color3.new(0, 0, 0), p)
end

local function getSize(p: string, size: UDim2) -- 1 equivalent call inferred from this helper
	local scale = size[p].Scale
	local offset = size[p].Offset
	local v = scale > 0 and offset > 0
	assert(not v, "Cannot have both scale and offset")

	if scale > 0 then
		return UDim.new(scale, 0)
	end

	return UDim.new(0, offset)
end

local function Button(props)
	local clicked = props.Clicked
	local selected = props.Selected
	local text = props.Text or ""

	local v, v2 = useSpring(1, 1, 40, true)
	local state, setState = useState(false)
	local state2, setState2 = useState(false)
	local v3 = useScale(1)
	local v4 = useRef()

	return createElement("Frame", {
		Size = props.Size,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		ZIndex = (state or state2) and 2 or 1
	}, {
		content = createElement("TextButton", {
			AutoButtonColor = false,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				selected and Enum.FontWeight.Heavy or Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			),
			Text = text,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = v:map(function(p)
				return 20 * p
			end),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			[Event.MouseButton1Down] = function()
				v2(1 - 0.2 * v3)

				if v4.current then
					setState2(true)
				end
			end,
			[Event.MouseButton1Up] = function()
				v2(state and 1 + 0.2 * v3 or 1)
				setState2(false)

				if not state2 then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				v2(1 + 0.2 * v3)
				setState(true)
			end,
			[Event.MouseLeave] = function()
				v2(1)
				setState(false)
			end
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
		})
	})
end

local function SelectButton(props)
	local color = props.Color
	local selected = props.Selected
	local size = props.Size
	local buttonSize = props.ButtonSize

	local position, v = useTween(
		UDim2.new(buttonSize.Scale * selected, buttonSize.Offset * selected, 0.5, 0),
		TweenInfo.new(0.1, Enum.EasingStyle.Sine),
		nil,
		true
	)

	React.useEffect(function()
		v(UDim2.new(buttonSize.Scale * selected, buttonSize.Offset * selected, 0.5, 0))
	end, { selected })

	return createElement("TextButton", {
		AutoButtonColor = false,
		Visible = selected >= 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Heavy, Enum.FontStyle.Normal),
		TextTransparency = 1,
		BackgroundTransparency = 0,
		BackgroundColor3 = color,
		Text = props.Selected,
		LayoutOrder = props.LayoutOrder,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextSize = 20,
		BorderSizePixel = 0,
		Size = size,
		Position = position,
		AnchorPoint = Vector2.new(0, 0.5),
		ZIndex = 0
	})
end

return function(props)
	local size = props.Size or UDim2.fromOffset(88, 48)
	local udim = UDim2.new(UDim.new(0, 0), getSize("Y", size))

	local v = useSound("Click")

	local disabled = props.Disabled == true
	local clicked = props.Clicked or function() end
	local values = props.Values or {}

	local color = Color3.fromRGB(13, 238, 103)

	if disabled then
		color = darken(color, 0.2) -- inferred equivalent call
	end

	local children = {}
	local selected = -1

	for k, value in values do
		if props.Selected == value then
			selected = k - 1
		end

		children[value] = createElement(Button, {
			Clicked = function()
				v()

				if not disabled then
					clicked(value)
				end
			end,
			LayoutOrder = k,
			Selected = props.Selected == value,
			Text = value,
			Size = size
		})
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.fromRGB(63, 63, 63),
		BackgroundTransparency = 0,
		AnchorPoint = props.AnchorPoint or Vector2.new(1, 0.5),
		Position = props.Position or UDim2.new(1, -16, 0.5, 0),
		Size = udim
	}, {
		content = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = udim,
			Visible = #values > 0,
			BackgroundTransparency = 1
		}, {
			uIListLayout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(189, 189, 189),
				LineJoinMode = Enum.LineJoinMode.Bevel,
				Thickness = 2
			}),
			children = React.createElement(React.Fragment, {}, children)
		}),
		select = createElement(SelectButton, {
			Color = color,
			Selected = selected,
			Size = size,
			ButtonSize = getSize("X", size) -- inferred equivalent call
		})
	})
end