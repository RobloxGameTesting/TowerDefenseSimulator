local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function RankDisplay(props)
	local icon = props.Icon
	return props.Visible and React.createElement("Frame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5),
		Size = props.Size or UDim2.fromScale(1, 1),
		Position = props.Position or UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 5
	}, {
		UIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
		RankDescriptionLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.6),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.8, 0.075),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 196, 85),
			ZIndex = 3,
			Text = props.RankDescriptionText
		}),
		UserRankLabel = React.createElement("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.7),
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(0.8, 0.125),
			FontFace = Font.fromName("Montserrat", Enum.FontWeight.Bold),
			TextScaled = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 3,
			Text = props.UserRankText
		}, {
			UIStroke = props.HighlightRank and React.createElement("UIStroke", {
				Color = Color3.fromRGB(255, 255, 255),
				Transparency = 0.85,
				Thickness = 2
			})
		}),
		RankImage = React.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.fromScale(0.6, 0.4),
			Position = UDim2.fromScale(0.51, 0.4),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Image = `rbxassetid://{icon}`,
			ScaleType = Enum.ScaleType.Fit
		})
	})
end

return RankDisplay