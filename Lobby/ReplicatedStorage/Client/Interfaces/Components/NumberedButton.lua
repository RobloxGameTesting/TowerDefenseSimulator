local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useRef = React.useRef
local useState = React.useState
local Event = React.Event

local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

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
	local v = useSound("Click")

	local color = props.Color or Color3.fromRGB(150, 150, 150)

	if disabled then
		color = Color3.fromRGB(150, 150, 150)
	end

	local v2 = useRef()
	local scale, v3 = useSpring(1, 0.6, 40, true)
	local v4, v5 = React.useBinding(false)
	local v6, v7 = React.useBinding(false)
	local v8 = useScale(1)

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(1, 0.5),
		Position = props.Position or UDim2.new(1, -8, 0.5, 0),
		Size = props.Size or UDim2.fromOffset(64, 80),
		BackgroundTransparency = 1
	}, {
		content = createElement("TextButton", {
			Size = UDim2.fromScale(1, 1),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			AutoButtonColor = false,
			Text = "",
			[Event.MouseButton1Down] = function()
				v3(1 - 0.1 * v8)

				local current = v2.current

				if current and isVisible(current) then
					v7(true)
				end
			end,
			[Event.MouseButton1Up] = function()
				local value = v6:getValue()

				v3(v4:getValue() and 1 + 0.1 * v8 or 1)
				v7(false)
				v()

				if not disabled and value and clicked then
					clicked()
				end
			end,
			[Event.MouseEnter] = function()
				v3(1 + 0.1 * v8)
				v5(true)
			end,
			[Event.MouseLeave] = function()
				v3(1)
				v5(false)
			end,
			[Event.Activated] = function()
				v()

				if clicked then
					clicked()
				end
			end
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			uiStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = props.Selected and 2 or 0,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			}),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.Text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextSize = 24,
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.65,
				Position = UDim2.fromScale(0, 1),
				Size = UDim2.new(1, 0, 0, 32)
			}, {
				uICorner1 = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				uIStroke = createElement("UIStroke", { Thickness = 2 })
			}),
			imageLabel = createElement("ImageLabel", {
				Image = "rbxassetid://" .. props.Icon,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0, 24),
				Size = UDim2.fromOffset(32, 32)
			})
		})
	})
end