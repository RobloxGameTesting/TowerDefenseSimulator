local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement
local useBinding = React.useBinding
local Event = React.Event

local function PlayButton(props)
	local clicked = props.Clicked or function() end
	local disabled = props.Disabled == true

	local v, v2 = useBinding(false)
	local v3, v4 = useBinding(false)
	local v5 = useScale(1)

	local v6 = useSound("Click")

	local scale, v7 = useSpring(1, 0.6, 40, true)
	local imageTransparency, v8 = useSpring(1, 1, 9, true)

	return createElement("TextButton", {
		Text = "",
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		LayoutOrder = props.LayoutOrder,
		Selectable = false,
		Size = props.Size or UDim2.fromScale(1, 1),
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		[Event.MouseButton1Down] = function()
			v7(1 - 0.1 * v5)

			v4(true)
		end,
		[Event.MouseButton1Up] = function()
			local value = v3:getValue()

			v7(v:getValue() and 1 + 0.1 * v5 or 1)
			v4(false)
			v6()

			if not disabled and value then
				clicked()
			end
		end,
		[Event.MouseEnter] = function()
			v7(1 + 0.1 * v5)
			v8(0)
			v2(true)
		end,
		[Event.MouseLeave] = function()
			v7(1)
			v8(1)
			v2(false)
		end
	}, {
		aspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 3 }),
		glow = createElement("ImageLabel", {
			Image = "rbxassetid://5948620849",
			AnchorPoint = Vector2.new(0.5, 0.5),
			ImageColor3 = Color3.fromRGB(15, 250, 54),
			ImageTransparency = imageTransparency,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(2.5, 2.5),
			ZIndex = 0
		}, {}),
		content = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 1)
		}, {
			scale = createElement("UIScale", { Scale = scale }),
			icon = createElement("ImageLabel", {
				Image = "rbxassetid://6319111989",
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.2, 0.475),
				Size = UDim2.fromScale(0.4, 0.8)
			}, {
				uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
			}),
			layout = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center
			}),
			padding = createElement("UIPadding", { PaddingBottom = UDim.new(0, 3) }),
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 15) }),
			uIStroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromRGB(40, 120, 0),
				Thickness = 2,
				Transparency = 0.2
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 255, 143)),
					ColorSequenceKeypoint.new(0.19, Color3.fromRGB(33, 255, 103)),
					ColorSequenceKeypoint.new(0.401, Color3.fromRGB(17, 251, 60)),
					ColorSequenceKeypoint.new(0.764, Color3.fromRGB(15, 250, 54)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 85, 0))
				}),
				Rotation = 90
			}),
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Text = props.Text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.9, 0.5),
				Size = UDim2.fromScale(0.55, 0.8),
				LayoutOrder = 1
			}, {
				uIStroke1 = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			})
		}),
		hint = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.new(0.5, 0, 0, -16),
			Size = UDim2.fromOffset(40, 40),
			Visible = false,
			ZIndex = 0
		}, {
			arrow = createElement("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=6143968813",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromOffset(16, 10)
			}),
			content1 = createElement("ImageLabel", {
				Image = "rbxassetid://2790389767",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 248, 248),
				AnchorPoint = Vector2.new(0.5, 0),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(1, 0, 1, -10)
			}, {
				textLabel1 = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					),
					Text = "Click to join a match!",
					TextColor3 = Color3.fromRGB(68, 68, 68),
					TextSize = 14,
					AnchorPoint = Vector2.new(0, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.fromScale(0, 0.5),
					Size = UDim2.fromScale(0.95, 0.85)
				}),
				uIPadding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 5),
					PaddingRight = UDim.new(0, 5)
				})
			})
		})
	})
end

return PlayButton