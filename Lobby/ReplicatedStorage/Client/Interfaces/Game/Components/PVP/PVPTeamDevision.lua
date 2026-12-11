local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function PVPTeamDevision(props)
	return createElement("Frame", {
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		ClipsDescendants = props.ClipsDescendants
	}, {
		background = createElement("CanvasGroup", {
			Size = props.backgroundSize or UDim2.fromScale(1, 1),
			Position = props.backgroundPosition or UDim2.fromScale(0.5, 0.5),
			AnchorPoint = props.backgroundAnchorPoint or Vector2.new(0.5, 0.5),
			ZIndex = -1
		}, {
			team1 = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(236, 36, 83),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2
			}, {
				uIGradient = createElement("UIGradient", {
					Rotation = 15,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(0.501, 1),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}),
			team2 = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 149, 248),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1)
			}),
			pattern = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Image = "rbxassetid://2151781758",
				ImageColor3 = Color3.fromRGB(11, 11, 11),
				ImageTransparency = 0.9,
				Position = UDim2.fromScale(0.5, 0.5),
				ScaleType = Enum.ScaleType.Tile,
				Size = UDim2.fromScale(1, 1),
				TileSize = UDim2.fromOffset(30, 60),
				ZIndex = 3
			}, {
				uIGradient1 = createElement("UIGradient", {
					Rotation = 90,
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				})
			}),
			corner = (props.backgroundCornerRadius or props.backgroundCornerRadiusScale) and createElement("UICorner", {
				CornerRadius = UDim.new(props.backgroundCornerRadiusScale, props.backgroundCornerRadius)
			})
		}),
		children = createElement(React.Fragment, {}, props.children)
	})
end

return React.memo(PVPTeamDevision)