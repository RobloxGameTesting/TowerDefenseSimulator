local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Icons = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement

local function MatchmakingMenu(props)
	local v = useScale(1, nil, true)
	local v2 = math.max(1, 1 + (1 - v))
	local v3 = useMediaQuery("medium", true)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.5,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.7)
	}, {
		uIGradient = createElement("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.3),
				NumberSequenceKeypoint.new(1, 1)
			})
		}),
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 1.7 }),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
			Text = "Matchmaking is currently in BETA!\nMore improvements will come over time!",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextTransparency = 0.4,
			TextWrapped = true,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 1, 8),
			Size = UDim2.fromScale(1, 0.08)
		}, {
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", { AspectRatio = 12 }),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.1, 0)
			})
		}),
		title = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, v2 * 0.025),
			Size = UDim2.fromScale(0.4, 0.1)
		}, {
			textLabel = createElement("TextLabel", {
				FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
				Text = props.title or "Choose a Gamemode",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.6)
			}, {
				uIStroke = createElement("UIStroke", {
					Color = Color3.fromRGB(102, 102, 102),
					Thickness = 4
				}, {
					uIGradient = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 40))
						}),
						Rotation = 90
					})
				})
			}),
			leave = createElement(IconButton, {
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromScale(0.7, 0.7),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Color = Color3.fromRGB(255, 60, 60),
				Clicked = props.onClose
			}, {
				aspectRatio = createElement("UIAspectRatioConstraint")
			})
		}),
		back = props.showBack and createElement(Button, {
			Icon = Icons.Previous,
			IconScale = 0.8,
			TextFontSize = 24,
			TextSize = UDim2.new(0, 80, 0.5, 0),
			Text = "Back",
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromOffset(200, 60),
			Position = v3:map(function(p)
				return p and UDim2.new(0.5, 0, 1, -20 * v) or UDim2.new(0, 25, 1, -15)
			end),
			Color = Color3.fromRGB(150, 150, 150),
			Clicked = props.onBack
		}, {
			scale = createElement("UIScale", {
				Scale = v3:map(function(p)
					return p and 1 * v or 0.35
				end)
			})
		}),
		children = createElement(React.Fragment, {}, props.children or {})
	})
end

return MatchmakingMenu