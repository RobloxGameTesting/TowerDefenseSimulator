local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function getScale(screenSize: Vector2?): number -- 1 equivalent call inferred from this helper
	return if screenSize and screenSize.X > 1200 then 0.5 else 1
end

local function MatchmakingResults(props)
	local scale = getScale(props.screenSize) -- inferred equivalent call

	return createElement("Frame", {
		Name = "Match",
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(scale, scale),
		Visible = props.visible ~= false
	}, {
		UIGridLayout = createElement("UIGridLayout", {
			Name = "UIGridLayout",
			CellPadding = UDim2.fromScale(0.05, 0.05),
			CellSize = UDim2.fromScale(0.4, 0.4),
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		UIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
			Name = "UIAspectRatioConstraint",
			AspectRatio = 1.5
		}),
		Children = createElement(React.Fragment, {}, props.children)
	})
end

return MatchmakingResults