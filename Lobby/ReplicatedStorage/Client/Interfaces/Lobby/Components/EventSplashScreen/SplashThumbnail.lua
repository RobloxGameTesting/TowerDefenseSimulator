local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Outline = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Outline)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	local v = {
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		Image = props.Image,
		ScaleType = Enum.ScaleType.Crop
	}
	local v2 = {
		uicorner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		outline = createElement(Outline, {
			Size = props.Size + UDim2.fromOffset(16, 16)
		}),
		label = createElement("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(0.9, 0, 0, 32),
			Position = UDim2.new(0.5, 0, 1, -32),
			FontFace = Font.fromEnum(Enum.Font.Cartoon),
			TextColor3 = Color3.fromRGB(255, 233, 120),
			TextScaled = true,
			Text = props.Description
		}, {
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 4,
				Transparency = 0.5,
				Color = Color3.fromRGB(0, 0, 0)
			})
		}),
		smallLabel = 0
	}
	local smallLabel

	if props.SmallDescription ~= nil then
		smallLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.new(0.9, 0, 0, 16),
			Position = UDim2.new(0.5, 0, 1, -12),
			FontFace = Font.fromEnum(Enum.Font.Cartoon),
			TextColor3 = Color3.fromRGB(255, 233, 120),
			TextScaled = true,
			Text = props.SmallDescription
		}, {
			uistroke = createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
				Thickness = 4,
				Transparency = 0.5,
				Color = Color3.fromRGB(0, 0, 0)
			})
		})
	end

	v2.smallLabel = smallLabel
	return createElement("ImageLabel", v, v2)
end