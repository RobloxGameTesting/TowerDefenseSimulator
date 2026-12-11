local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function DisplayPannel(props)
	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
		Position = props.Position or UDim2.fromScale(1, 0),
		Size = UDim2.fromScale(0.45, 1),
		Visible = props.Visible
	}, props.children)
end

return React.memo(DisplayPannel)