local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

local v = { "rbxassetid://125938892764417", "rbxassetid://125938892764417", "rbxassetid://98559647268239" }

local memo = React.memo

local VideoButton = require(script.Parent.VideoButton)

local function VideoFrame(props)
	local children = {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0.1, 0)
		}, {
			AspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
		})
	}

	for i = 1, 3 do
		children[`VideoButton_{i}`] = React.createElement(VideoButton, {
			Size = UDim2.fromScale(0.3, 1),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			LayoutOrder = i,
			image = v[i] or "",
			state = props.videoStates[i],
			onActivated = function()
				if props.videoStates[i] == "claim" then
					props.onVideoClaimed(i)
				end
			end
		})
	end

	return React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = props.Position or UDim2.fromScale(0.374, 0.083),
		Size = props.Size or UDim2.fromScale(0.597, 0.852),
		BackgroundTransparency = 1
	}, {
		videoHolder = React.createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(0.5, 0.5),
				Size = UDim2.fromScale(0.8, 0.8),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1
			},
			children
		)
	})
end

return memo(VideoFrame)