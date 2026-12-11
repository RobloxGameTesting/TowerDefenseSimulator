local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestProgressBar = require(script.Parent.QuestProgressBar)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local textStroke = StudioElements.textStroke

local function textSizeConstraint(maxTextSize: number, value: number?) -- 1 equivalent call inferred from this helper
	return createElement("UITextSizeConstraint", {
		MaxTextSize = maxTextSize,
		MinTextSize = value or 8
	})
end

return function(props)
	return createElement(React.Fragment, {}, {
		CurrentObjectiveLabel = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0.75, 0, 0.11, 0),
			Size = UDim2.new(0.38, 0, 0.06, 0),
			Text = props.Label,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 26,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.35 }),
			TextSizeConstraint = textSizeConstraint(26, props.IsMobile and 9 or 10) -- inferred equivalent call
		}),
		Progression = createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.75, 0, 0.26, 0),
				Size = UDim2.new(0.42, 0, 0.15, 0)
			},
			{
				Description = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Regular,
						Enum.FontStyle.Normal
					),
					Position = UDim2.new(0.39, 0, 0.32, 0),
					Size = UDim2.new(0.68, 0, 0.36, 0),
					Text = props.Description,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left
				}, {
					TextSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = 20,
						MinTextSize = 9
					})
				}),
				Value = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Regular,
						Enum.FontStyle.Normal
					),
					Position = UDim2.new(0.87, 0, 0.32, 0),
					Size = UDim2.new(0.24, 0, 0.36, 0),
					Text = props.Value,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Right
				}, {
					TextSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = 20,
						MinTextSize = 9
					})
				}),
				Bar = createElement(QuestProgressBar, {
					Position = UDim2.new(0.5, 0, 0.76, 0),
					Progress = props.Progress,
					Size = UDim2.new(0.96, 0, 0.18, 0)
				})
			}
		)
	})
end