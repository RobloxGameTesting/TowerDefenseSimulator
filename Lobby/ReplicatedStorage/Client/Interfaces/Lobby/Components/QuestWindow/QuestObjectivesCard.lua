local ReplicatedStorage = game:GetService("ReplicatedStorage")

local QuestObjectiveList = require(script.Parent.QuestObjectiveList)
require(ReplicatedStorage.Shared.Types.QuestTypes)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

return function(props)
	local v = {
		Stroke = scaledStroke({
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 0.012,
			Transparency = 0.4
		}),
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0.0417, 0) }),
		Gradient = createElement("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
			}),
			Rotation = 90
		}),
		Padding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 20),
			PaddingLeft = UDim.new(0, 18),
			PaddingRight = UDim.new(0, 18),
			PaddingTop = UDim.new(0, 14)
		}),
		Title = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0, 0),
			Size = UDim2.new(1, 0, 0.16, 0),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = props.ZIndex
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 28,
				MinTextSize = 13
			}),
			Stroke = textStroke({ Color = Color3.fromRGB(0, 0, 0), Transparency = 0.3 })
		}),
		ObjectivesHeader = createElement("TextLabel", {
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0, 0, 0.17, 0),
			Size = UDim2.new(1, 0, 0.07, 0),
			Text = props.ObjectivesLabel,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = props.ZIndex
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 19,
				MinTextSize = 10
			})
		}),
		Objectives = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 0, 0.255, 0),
				Size = UDim2.new(1, 0, 0.59, 0),
				ZIndex = props.ZIndex
			},
			{
				List = createElement(QuestObjectiveList, {
					ActiveObjectiveIndex = props.ActiveObjectiveIndex,
					Record = props.Record,
					ZIndex = props.ZIndex
				})
			}
		)
	}

	for k, v2 in props.ActionChildren or {} do
		v[k] = v2
	end

	return createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(56, 56, 56),
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Position = props.Position or UDim2.new(0.29, 0, 0.5, 0),
		Size = props.Size or UDim2.new(0.42, 0, 0.86, 0),
		ZIndex = props.ZIndex
	}, v)
end