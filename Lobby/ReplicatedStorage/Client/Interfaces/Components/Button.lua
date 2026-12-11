local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local TutorialStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.TutorialStore)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)

local useSpring = ReactFlow.useSpring

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useBinding = React.useBinding
local Event = React.Event

local function darken(color: Color3, p: number)
	return color:Lerp(Color3.new(0, 0, 0), p)
end

local function isVisible(current)
	if not current.Visible then
		return false
	end

	local parent = current.Parent

	while parent do
		if parent:IsA("ScreenGui") then
			return parent.Enabled
		end

		if parent:IsA("GuiObject") and not parent.Visible then
			return false
		end

		parent = parent.Parent
	end

	return true
end

return function(props)
	local clicked = props.Clicked or function() end
	local onHold = props.OnHold or function() end
	local disabled = props.Disabled == true
	local backgroundTransparency = props.BackgroundTransparency or 0
	local color = props.Color or Color3.fromRGB(109, 243, 72)

	if disabled then
		color = Color3.fromRGB(150, 150, 150)
	end

	local v = useSound("Click")
	local scale, v2 = useSpring({ start = 1, damper = 0.6, speed = 40 })
	local v3, v4 = useBinding(false)
	local v5, v6 = useBinding(false)
	local v7 = useScale(1)
	local v8 = props.TextPosition == nil
	local automaticSize

	if props.TextAutomaticSize == nil then
		if props.TextSize == nil then
			automaticSize = Enum.AutomaticSize.X
		end
	else
		automaticSize = props.TextAutomaticSize
	end

	local textScaled

	if props.TextScaled == nil then
		textScaled = props.TextFontSize == nil
	else
		textScaled = props.TextScaled
	end

	local textSize = props.TextSize or UDim2.new(0, 0, 0.5, 0)

	local ref = props.REF or useRef()

	useEffect(function()
		local spotlightRefName = props.SpotlightRefName

		if not spotlightRefName then
			return
		end

		if props.Visible then
			TutorialStore.addValidInstanceOrRef(spotlightRefName, ref)
		else
			TutorialStore.removeValidInstanceOrRef(spotlightRefName)
		end
	end, { props.Visible, props.SpotlightRefName })

	local v9 = {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		LayoutOrder = props.LayoutOrder or 1,
		Position = props.Position or UDim2.new(0.5, 0, 1, -32),
		Size = props.Size or UDim2.fromOffset(220, 44),
		BackgroundTransparency = 1,
		Visible = props.Visible,
		ZIndex = React.joinBindings({ v5, v3 }):map(function(list)
			local v9, v10 = unpack(list)
			return (props.ZIndex or 0) + ((v9 or v10) and 1 or 0)
		end),
		ref = ref
	}
	local children

	if props.children then
		children = createElement(React.Fragment, {}, props.children) or nil
	end

	local v10 = {}
	v10.Image = props.BackgroundIcon or "rbxassetid://8429088937"
	local scaleType

	if not props.BackgroundIcon then
		scaleType = Enum.ScaleType.Slice
	end

	v10.ScaleType = scaleType
	local sliceCenter

	if not props.BackgroundIcon then
		sliceCenter = Rect.new(8, 8, 152, 32)
	end

	v10.SliceCenter = sliceCenter
	v10.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	v10.BackgroundTransparency = 1
	v10.ImageColor3 = v3:map(function(p)
		if p then
			return (color:Lerp(Color3.new(0, 0, 0), 0.4))
		end

		return color
	end)

	v10.ImageTransparency = backgroundTransparency
	v10.Position = UDim2.fromScale(0.5, 0.5)
	v10.AnchorPoint = Vector2.new(0.5, 0.5)
	v10.Size = UDim2.fromScale(1, 1)

	v10[Event.MouseButton1Down] = function()
		v2({
			start = 1,
			target = 1 - 0.1 * v7
		})

		local current = ref.current

		if current and isVisible(current) then
			v6(true)
			onHold()
		end
	end

	v10[Event.MouseButton1Up] = function()
		local value = v5:getValue()
		v2({ target = 1.1 })
		v6(false)
		v()

		if not disabled and value then
			clicked()
		end
	end

	v10[Event.MouseEnter] = function()
		v2({
			start = 1,
			target = 1 + 0.1 * v7
		})
		v4(true)

		if props.OnHover then
			props.OnHover()
		end
	end

	v10[Event.MouseLeave] = function()
		v2({
			target = 1,
			start = 1 + 0.1 * v7
		})
		v4(false)

		if props.OnUnhover then
			props.OnUnhover()
		end
	end
	local v11 = {
		scale = createElement("UIScale", { Scale = scale }),
		listLayout = 0,
		icon = 0,
		value = 0
	}
	local listLayout

	if v8 then
		listLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	end

	v11.listLayout = listLayout
	local icon

	if props.Icon then
		icon = createElement("ImageLabel", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Image = props.Icon,
			Size = UDim2.fromScale(1, 1),
			SizeConstraint = Enum.SizeConstraint.RelativeYY
		}, { createElement("UIScale", {
				Scale = props.IconScale or 1
			}) })
	end

	v11.icon = icon
	local v12

	if not (props.Text == "" or not props.Text) then
		local v13 = {
			FontFace = props.Font or Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = props.Text or "",
			TextColor3 = props.TextColor or Color3.fromRGB(255, 255, 255),
			TextSize = props.TextFontSize or 24,
			TextScaled = textScaled,
			TextTransparency = props.TextTransparency,
			TextXAlignment = 0,
			TextYAlignment = 0,
			AutomaticSize = 0,
			AnchorPoint = 0,
			BackgroundColor3 = 0,
			BackgroundTransparency = 1,
			LayoutOrder = 2,
			Position = 0,
			Size = 0
		}
		local textXAlignment

		if props.Icon then
			textXAlignment = Enum.TextXAlignment.Left
		else
			textXAlignment = Enum.TextXAlignment.Center
		end

		v13.TextXAlignment = textXAlignment

		v13.TextYAlignment = Enum.TextYAlignment.Center
		v13.AutomaticSize = automaticSize
		v13.AnchorPoint = Vector2.new(0.5, 0.5)
		v13.BackgroundColor3 = Color3.fromRGB(255, 255, 255)

		v13.Position = props.TextPosition or UDim2.fromScale(0.5, 0.5)
		v13.Size = textSize
		local v14 = {
			uIStroke = createElement("UIStroke", {
				LineJoinMode = Enum.LineJoinMode.Miter,
				Thickness = props.TextStrokeThickness or 2,
				Transparency = props.TextStrokeTransparency or 0.5,
				Color = props.TextStrokeColor
			}),
			padding = 0
		}
		local padding

		if props.TextPadding then
			padding = createElement("UIPadding", {
				PaddingTop = props.TextPadding.Top,
				PaddingRight = props.TextPadding.Right,
				PaddingBottom = props.TextPadding.Bottom,
				PaddingLeft = props.TextPadding.Left
			})
		end

		v14.padding = padding
		v12 = createElement("TextLabel", v13, v14)
	end

	v11.value = v12
	return createElement("Frame", v9, {
		children = children,
		content = createElement("ImageButton", v10, v11)
	})
end