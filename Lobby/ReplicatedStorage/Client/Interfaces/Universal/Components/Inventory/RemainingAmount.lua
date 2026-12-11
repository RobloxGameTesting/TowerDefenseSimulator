local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local createElement = React.createElement
return (React.memo(function(p)
	local scale = useScale(1, nil, true, nil, false, true)

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = 0.4,
		Position = p.position or UDim2.fromScale(1.21584e-7, 0.603488),
		Size = UDim2.fromOffset(0, 40),
		ZIndex = 2
	}, {
		uIScale = createElement("UIScale", { Scale = scale }),
		archetype = createElement("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Position = UDim2.fromScale(0, 0.5),
			Size = UDim2.fromScale(0, 0.65),
			Text = `{p.amount} Remaining`,
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = 25,
			TextXAlignment = Enum.TextXAlignment.Left
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 2 })
		}),
		uIStroke = createElement("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }),
		uICorner = createElement("UICorner", { CornerRadius = UDim.new(0.2, 0) }),
		uIPadding = createElement("UIPadding", {
			PaddingBottom = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 12)
		})
	})
end))