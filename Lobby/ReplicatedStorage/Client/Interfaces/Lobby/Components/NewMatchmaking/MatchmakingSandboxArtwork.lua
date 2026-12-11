local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

local ImageLabel = require(ReplicatedStorage.Client.Interfaces.Components.ImageLabel)

local createElement = React.createElement
local memo = React.memo
local useState = React.useState

local colorSequence = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 203, 251)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 81, 160))
})

local function MatchmakingSandboxArtwork(props)
	local state, setState = useState(Enum.DominantAxis.Width)
	local state2, setState2 = useState(UDim2.fromScale(1, 1))
	local imageOffset = props.imageOffset or UDim2.fromScale(0, 0)
	local v = math.max(props.imageScale or 1, 0)

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Size = UDim2.fromScale(1, 1)
		},
		{
			Background = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(8, 203, 251),
				BorderSizePixel = 0,
				Position = props.artworkOffset:map(function(p)
					return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(p.X * 0.35, p.Y * 0.35)
				end),
				Size = UDim2.fromScale(1.08, 1.08),
				ZIndex = 1,
				[React.Change.AbsoluteSize] = function(p)
					local absoluteSize = p.AbsoluteSize
					local v2 = math.max(absoluteSize.X, absoluteSize.Y)
					local v3

					if absoluteSize.X >= absoluteSize.Y then
						v3 = Enum.DominantAxis.Width
					else
						v3 = Enum.DominantAxis.Height
					end

					setState(v3)

					setState2(UDim2.fromOffset(v2, v2))
				end
			}, {
				Gradient = createElement("UIGradient", { Color = colorSequence, Rotation = -120 }),
				GridTexture = createElement(ImageLabel, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Image = 80830170555292,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = Enum.ScaleType.Tile,
					Size = state2,
					TileSize = UDim2.fromScale(0.3, 0.3),
					ZIndex = 1,
					disableSpinner = true
				}, {
					AspectRatio = createElement("UIAspectRatioConstraint", {
						AspectRatio = 1,
						DominantAxis = state
					})
				})
			}),
			Foreground = createElement(ImageLabel, {
				AnchorPoint = Vector2.new(0.5, 0.4),
				BackgroundTransparency = 1,
				Image = props.foregroundImage,
				Position = UDim2.fromScale(0.5, 0.5) + imageOffset,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromScale(v * 2, v * 2),
				ZIndex = 2,
				disableSpinner = true
			})
		}
	)
end

return memo(MatchmakingSandboxArtwork)