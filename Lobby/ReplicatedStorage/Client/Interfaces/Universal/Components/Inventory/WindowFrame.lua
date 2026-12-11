local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function WindowFrame(props)
	local children = {}

	for k, child in props.children do
		if k ~= "otherChildren" then
			children[k] = child
		end
	end

	return createElement("Frame", {
		BackgroundColor3 = Color3.new(),
		BackgroundTransparency = props.filterBackgroundTransparency or 0.4,
		Size = props.size or UDim2.fromScale(0.55, 1),
		Position = props.position or UDim2.fromScale(0, 0),
		AnchorPoint = props.anchorPoint or Vector2.new(0, 0),
		Visible = props.Visible
	}, {
		filter = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(56, 56, 56),
			Position = UDim2.fromScale(0.5, 0),
			Size = props.filterSize or UDim2.new(1, 30, 0.082, 0)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
			uIStroke = createElement("UIStroke", {
				Color = Color3.fromRGB(33, 33, 33),
				Thickness = 2
			}),
			uIGradient = createElement("UIGradient", {
				Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(130, 130, 130))
				}),
				Rotation = 90
			})
		}, children),
		children = createElement(React.Fragment, nil, props.children.otherChildren or {}),
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=9239716855",
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		}),
		uICorner = createElement("UICorner"),
		dropShadow2 = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=9239716855",
			Position = UDim2.fromScale(0.5, 0.505097),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 0.989806, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = -1
		})
	})
end

return React.memo(WindowFrame)