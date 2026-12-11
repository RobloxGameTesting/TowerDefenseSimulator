local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local React = require(ReplicatedStorage.Shared.UI.React)
local StudioElements = require(script.Parent.StudioElements)

local createElement = React.createElement
local scaledStroke = StudioElements.scaledStroke
local textStroke = StudioElements.textStroke

return function(props)
	local objective = props.Objective
	local layoutOrder = props.LayoutOrder
	local current = objective.current or 0
	local amount = objective.amount or 0
	local v = amount <= current
	local v2

	if props.ObjectiveMode == "SEQUENTIAL" and props.ActiveObjectiveIndex < layoutOrder then
		v2 = not v
	else
		v2 = false
	end

	local description = objective.description or objective.id
	local formatted = `{Comma((math.floor((math.min(current, amount)))))}/{Comma(amount)}`
	local color

	if v then
		color = Color3.fromRGB(57, 181, 74)
	elseif v2 then
		color = Color3.fromRGB(160, 160, 160)
	else
		color = Color3.fromRGB(255, 255, 255)
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.fromRGB(18, 18, 18),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		Size = UDim2.new(1, 0, 0, props.RowHeight or 58),
		ZIndex = props.ZIndex
	}, {
		Corner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
		Stroke = scaledStroke({
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 0.006,
			Transparency = 0.78
		}),
		StatusIcon = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			Image = v and "rbxassetid://15303988233" or "rbxassetid://81755509462428",
			ImageTransparency = v2 and 0.45 or 0,
			Position = UDim2.new(0, 10, 0.5, 0),
			ScaleType = Enum.ScaleType.Fit,
			Size = UDim2.fromOffset(28, 28),
			ZIndex = props.ZIndex
		}),
		Description = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(0, 48, 0.5, 0),
			Size = UDim2.new(0.68, -48, 0.78, 0),
			Text = description,
			TextColor3 = color,
			TextScaled = true,
			TextTransparency = v2 and 0.3 or 0,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = props.ZIndex
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 18,
				MinTextSize = 10
			}),
			Stroke = textStroke({
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 0.03,
				Transparency = 0.45
			})
		}),
		Value = createElement("TextLabel", {
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.new(1, -12, 0.5, 0),
			Size = UDim2.fromScale(0.3, 0.7),
			Text = formatted,
			TextColor3 = color,
			TextScaled = true,
			TextTransparency = v2 and 0.3 or 0,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = props.ZIndex
		}, {
			TextSizeConstraint = createElement("UITextSizeConstraint", {
				MaxTextSize = 18,
				MinTextSize = 10
			}),
			Stroke = textStroke({
				Color = Color3.fromRGB(0, 0, 0),
				Thickness = 0.03,
				Transparency = 0.45
			})
		})
	})
end