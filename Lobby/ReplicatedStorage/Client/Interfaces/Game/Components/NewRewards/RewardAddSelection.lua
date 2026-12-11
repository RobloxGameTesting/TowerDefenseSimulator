local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local React = require(ReplicatedStorage.Shared.UI.React)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local createElement = React.createElement

local function RewardAddSelection(props)
	local v = useTransparencyModifier(props.transparency)

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		Position = UDim2.fromScale(0, 1.025),
		Size = UDim2.fromScale(1, 0.17193),
		BackgroundTransparency = v(0.1),
		Visible = not props.hasVIP
	}, {
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
		uIStroke = createElement("UIStroke", {
			Color = Color3.new(1, 1, 1),
			Thickness = 3,
			Transparency = v(0.86)
		}),
		gamepass = createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "rbxassetid://124682982561761",
			Position = UDim2.fromScale(0.0148503, 0.10304),
			ScaleType = Enum.ScaleType.Fit,
			ImageTransparency = props.transparency,
			Size = UDim2.fromScale(0.0628036, 0.77551)
		}),
		textContainer = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.0869176, 0.0395446),
				Size = UDim2.fromScale(0.591398, 0.918367)
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0.025, 0),
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				adTitle = createElement("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					Rotation = 90,
					Size = UDim2.fromScale(0.621539, 0.4375),
					Text = "VIP",
					TextColor3 = Color3.new(1, 1, 1),
					TextSize = 32,
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = props.transparency
				}, {
					iStroke = createElement("UIStroke", { Thickness = 3.2, Transparency = v(0.74) }),
					iGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 238, 0)),
							ColorSequenceKeypoint.new(0.508651, Color3.fromRGB(255, 210, 28)),
							ColorSequenceKeypoint.new(0.513841, Color3.fromRGB(255, 192, 32)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 115, 0))
						}),
						Rotation = 90
					})
				}),
				tagLine = createElement("TextLabel", {
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Position = UDim2.fromScale(0, 0.38),
					RichText = true,
					Size = UDim2.fromScale(1, 0.34),
					Text = "Earn <font color=\"#ffca2c\">1.25X</font> more XP by becoming a VIP",
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = props.transparency
				}),
				uIPadding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0.0151515, 0),
					PaddingTop = UDim.new(0.111111, 0)
				})
			}
		),
		price = createElement(GlowButton, {
			AnchorPoint = Vector2.new(0.985000014, 0.5),
			color = Color3.fromRGB(80, 255, 86),
			ImageColor3 = Color3.fromRGB(89, 255, 186),
			Position = UDim2.fromScale(0.985, 0.5),
			ScaleType = Enum.ScaleType.Tile,
			Selectable = false,
			Size = UDim2.fromScale(0.163082, 0.602041),
			text = `{props.vipPrice} `,
			stroke = true,
			textScale = 1.2,
			transparency = props.transparency,
			clicked = function()
				if props.vipClicked then
					props.vipClicked()
				end
			end
		})
	})
end

return React.memo(RewardAddSelection)