local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

return function(props)
	return createElement("ImageLabel", {
		BackgroundTransparency = 1,
		ImageTransparency = props.transparency,
		ImageColor3 = props.color,
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Size = props.Size or UDim2.new(1, 0, 1, 0),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Image = "rbxassetid://" .. (props.Image or "15644830771")
	})
end