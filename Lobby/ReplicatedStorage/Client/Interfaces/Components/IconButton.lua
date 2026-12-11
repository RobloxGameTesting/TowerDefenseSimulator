local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef
local useState = React.useState
local Event = React.Event

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local function darken(color, p) -- 1 equivalent call inferred from this helper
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
	local clicked = props.Clicked
	local disabled = props.Disabled == true
	local transparency = props.Transparency or 0

	local v = useSound("Click")

	local color = props.Color or Color3.fromRGB(109, 243, 72)

	if disabled then
		color = Color3.fromRGB(150, 150, 150)
	end

	local ref = useRef()
	local scale, v2 = useSpring(1, 0.6, 40, true)
	local v3, v4 = React.useBinding(false)
	local v5, v6 = React.useBinding(false)
	local v7 = useScale(1)

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
		Position = props.Position or UDim2.new(0, 10, 0.5, 0),
		Size = props.Size or UDim2.fromOffset(44, 44),
		SizeConstraint = props.SizeConstraint,
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder,
		ZIndex = props.ZIndex,
		Rotation = props.Rotation,
		ref = ref
	}, {
		UIAspectRatioConstraint = props.AspectRatio and createElement("UIAspectRatioConstraint", {
			AspectRatio = props.AspectRatio
		}) or createElement(React.Fragment),
		content = createElement("TextButton", {
			Text = "",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			[Event.MouseButton1Down] = function()
				v2(1 - 0.1 * v7)

				local current = ref.current

				if current and isVisible(current) then
					v6(true)
				end
			end,
			[Event.MouseButton1Up] = function()
				local value = v5:getValue()

				v2(v3:getValue() and 1 + 0.1 * v7 or 1)
				v6(false)
				v()

				if not disabled and value and clicked then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				v2(1 + 0.1 * v7)
				v4(true)
			end,
			[Event.MouseLeave] = function()
				v2(1)
				v4(false)
			end
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			content = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = color,
				BackgroundTransparency = transparency,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}, {
				uICorner1 = createElement("UICorner", {
					CornerRadius = props.CornerRadius or UDim.new(0, 6)
				}),
				uIStroke3 = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = darken(color, 0.2), -- inferred equivalent call
					Thickness = 2,
					Transparency = transparency
				}),
				UIShadow = createElement("UIShadow", {
					Color = Color3.fromRGB(0, 0, 0),
					BlurRadius = UDim.new(0.2, 0),
					Transparency = transparency,
					Spread = UDim2.fromOffset(0, 0),
					Offset = UDim2.fromOffset(0, 2)
				}),
				icon = createElement("ImageLabel", {
					Image = props.Icon or "rbxassetid://9674219565",
					ImageColor3 = Color3.fromRGB(235, 235, 235),
					ImageTransparency = transparency,
					ScaleType = Enum.ScaleType.Fit,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(0.6, 0.6)
				}, {
					uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
				})
			})
		}),
		children = createElement(React.Fragment, {}, props.children or {})
	})
end