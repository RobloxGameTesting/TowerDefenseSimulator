local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function Holder(props)
	local size = props.Size
	local position = props.Position

	local children = {
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		UIStroke = React.createElement("UIStroke", {
			Color = Color3.fromRGB(255, 255, 255),
			Thickness = 1
		})
	}

	local children2 = props.children

	if children2 then
		for k, child in children2 do
			children[k] = child
		end
	end

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = position,
		Size = size,
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.35,
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None
	}, children)
end

return React.memo(Holder)