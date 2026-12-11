local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsButton = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.NewsButton)
local React = require(ReplicatedStorage.Packages.React)

return function(text: string, layoutOrder: number, clicked)
	return React.createElement("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, {
		Button = React.createElement(NewsButton, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Color = Color3.fromRGB(0, 170, 255),
			LayoutOrder = layoutOrder,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.25, 0.85),
			Text = text,
			ZIndex = 3,
			Clicked = clicked
		})
	})
end