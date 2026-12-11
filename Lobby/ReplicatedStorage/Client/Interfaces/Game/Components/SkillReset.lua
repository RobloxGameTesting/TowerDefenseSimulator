local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Shared.UI.Comma)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useGroupAnimation = ReactFlow.useGroupAnimation
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useAnimation = ReactFlow.useAnimation
local Spring = ReactFlow.Spring

local color = Color3.fromRGB(255, 42, 42)
local color2 = Color3.fromRGB(255, 243, 68)

local function SkillReset(props)
	local visible = props.Visible
	local exitCallback = props.ExitCallback
	local purchaseCallback = props.PurchaseCallback
	local refundCost = props.refundCost
	local refundSkillPoints = props.refundSkillPoints

	local v, v2 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				backgroundPosition = Spring({
					target = UDim2.fromScale(0.5, 0.5),
					speed = 9,
					damper = 0.55
				}),
				backgroundSize = Spring({
					target = UDim2.new(0.4, 150, 0.15, 150),
					speed = 10,
					damper = 0.45
				}),
				rotation = Spring({ target = 0, speed = 12, damper = 0.5 }),
				backgroundTransparency = Spring({ target = 0.1, speed = 12, damper = 1 })
			},
			{
				timestamp = 0.01,
				titlePosition = Spring({
					target = UDim2.fromScale(0, 0.065),
					speed = 11,
					damper = 0.5
				}),
				titleTransparency = Spring({ target = 0, speed = 10, damper = 1 })
			},
			{
				timestamp = 0.1,
				imagePosition = Spring({
					target = UDim2.fromScale(0.49, 0.4),
					speed = 11,
					damper = 0.5
				}),
				imageTransparency = Spring({ target = 0, speed = 10, damper = 1 })
			},
			{
				timestamp = 0.2,
				costPosition = Spring({
					target = UDim2.fromScale(0.5, 0.695),
					speed = 12,
					damper = 0.5
				}),
				costTransparency = Spring({ target = 0, speed = 10, damper = 1 }),
				returnPosition = Spring({
					target = UDim2.fromScale(0.5, 0.805),
					speed = 11,
					damper = 0.55
				}),
				returnTransparency = Spring({ target = 0, speed = 10, damper = 1 })
			},
			{
				timestamp = 0.275,
				buttonsPosition = Spring({
					target = UDim2.fromScale(0.5, 0.94),
					speed = 11,
					damper = 0.4
				}),
				buttonsSize = Spring({
					target = UDim2.fromScale(0.8, 0.11),
					speed = 12,
					damper = 0.45
				})
			}
		}),
		disable = useAnimation({
			backgroundPosition = Spring({ target = UDim2.fromScale(0.5, 0.75), speed = 12 }),
			backgroundSize = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 12 }),
			rotation = Spring({ target = 0, speed = 10 }),
			titlePosition = Spring({ target = UDim2.fromScale(0, 1), speed = 13, damper = 0.6 }),
			titleTransparency = Spring({ target = 1, speed = 12, damper = 1 }),
			imagePosition = Spring({ target = UDim2.fromScale(0.49, 1), speed = 12, damper = 0.6 }),
			imageTransparency = Spring({ target = 1, speed = 12, damper = 1 }),
			costPosition = Spring({ target = UDim2.fromScale(0.5, 1), speed = 11, damper = 0.5 }),
			costTransparency = Spring({ target = 1, speed = 12, damper = 1 }),
			returnPosition = Spring({ target = UDim2.fromScale(0.5, 1.2), speed = 11, damper = 0.5 }),
			returnTransparency = Spring({ target = 1, speed = 12, damper = 1 }),
			backgroundTransparency = Spring({ target = 1, speed = 12, damper = 1 }),
			buttonsSize = Spring({ target = UDim2.fromScale(0, 0), speed = 11, damper = 0.25 }),
			buttonsPosition = Spring({
				target = UDim2.fromScale(0.5, 1.1),
				speed = 11,
				damper = 0.4
			})
		})
	}, {
		backgroundPosition = UDim2.fromScale(0.5, 0.75),
		backgroundSize = UDim2.new(0, 0, 0, 0),
		rotation = 0,
		titlePosition = UDim2.fromScale(0, 1),
		titleTransparency = 1,
		imagePosition = UDim2.fromScale(0.49, 1),
		imageTransparency = 1,
		costPosition = UDim2.fromScale(0.5, 1),
		costTransparency = 1,
		returnPosition = UDim2.fromScale(0.5, 1.2),
		returnTransparency = 1,
		buttonsPosition = UDim2.fromScale(0.5, 1.1),
		backgroundTransparency = 1,
		buttonsSize = UDim2.fromScale(0, 0)
	})

	useReactBindings(function(p)
		if p then
			v2("enable")
		else
			v2("disable")
		end
	end, { visible })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 2),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = v.backgroundTransparency,
		ZIndex = 1000,
		Visible = visible
	}, {
		PromptBackground = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v.backgroundPosition,
			Size = v.backgroundSize,
			BorderSizePixel = 0,
			BackgroundTransparency = 0.1,
			BackgroundColor3 = Color3.fromRGB(25, 25, 25),
			ZIndex = 100,
			Rotation = v.rotation
		}, {
			UIAspectRatio = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 0.875,
				AspectType = Enum.AspectType.FitWithinMaxSize
			}),
			UIStroke = React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Thickness = 2,
				Transparency = 0.8,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				LineJoinMode = Enum.LineJoinMode.Round
			}),
			UICornerRadius = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
			Title = React.createElement("TextLabel", {
				Size = UDim2.fromScale(1, 0.09),
				Position = v.titlePosition,
				Text = "Reset Skills?",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextTransparency = v.titleTransparency,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				BackgroundTransparency = 1,
				ZIndex = 1
			}),
			SkillImage = React.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(0.7, 0.45),
				Position = v.imagePosition,
				ImageTransparency = v.imageTransparency,
				Image = Icons.Skills,
				BackgroundTransparency = 1,
				ZIndex = 1
			}),
			Cost = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromScale(0.8, 0.045),
				Position = v.costPosition,
				TextTransparency = v.costTransparency,
				Text = `This will cost you <font color = "#FFF344">{Comma((math.floor(refundCost)))}</font> coins!`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				RichText = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				BackgroundTransparency = 1,
				ZIndex = 1
			}),
			Return = React.createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.fromScale(0.675, 0.09),
				Position = v.returnPosition,
				TextTransparency = v.returnTransparency,
				Text = `You will receive <font color = "#4dff44">{Comma((math.floor(refundSkillPoints)))}</font> skill credits back`,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				RichText = true,
				BackgroundTransparency = 1,
				ZIndex = 1,
				TextYAlignment = Enum.TextYAlignment.Top
			}),
			ButtonFrame = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				Position = v.buttonsPosition,
				Size = v.buttonsSize,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ZIndex = 100
			}, {
				UIListLayout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0.1, 0)
				}),
				Purchase = React.createElement(GlowButton, {
					Size = UDim2.fromScale(0.35, 0.7),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 0.95),
					color = color,
					textColor = color2,
					text = `{Comma(refundCost)}`,
					icon = Icons.Coins,
					clicked = purchaseCallback,
					LayoutOrder = 1
				}),
				Exit = React.createElement(GlowButton, {
					Size = UDim2.fromScale(0.35, 0.7),
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 0.95),
					LayoutOrder = 2,
					clicked = exitCallback,
					textColor = Color3.fromRGB(50, 50, 50),
					text = "Exit"
				})
			})
		})
	})
end

return SkillReset