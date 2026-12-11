local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	DesiredType = "Word",
	render = function(state, p: number)
		local v = state.container:Get()

		if v == state.root then
			v = state.labels:Get()[1]
		end

		local stroke = state.Stroke == true

		for _, parent in ipairs(state.labels:Get()) do
			parent.TextColor3 = Color3.fromRGB(129, 129, 129)

			if not stroke then
				Create("UIStroke", {
					Name = "UIStroke",
					Color = Color3.fromRGB(85, 84, 84),
					Thickness = 4,
					Transparency = 0.47,
					Parent = parent
				})
			end
		end

		if not stroke then
			state.Stroke = true
		end

		if not state.Background then
			state.Background = Create("Frame", {
				Name = "Frame",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = v.Position,
				Size = v.Size,
				AnchorPoint = v.AnchorPoint,
				Parent = v.Parent,
				ZIndex = -1,
				[Children] = { Create("ImageLabel", {
						Name = "ImageLabel",
						Image = "rbxassetid://13925567750",
						ResampleMode = Enum.ResamplerMode.Pixelated,
						ScaleType = Enum.ScaleType.Tile,
						TileSize = UDim2.fromOffset(50, 50),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BorderColor3 = Color3.fromRGB(0, 0, 0),
						BorderSizePixel = 0,
						Position = UDim2.fromScale(-0.145, -0.145),
						Size = UDim2.fromScale(4, 4),
						ZIndex = -1
					}) }
			})
		end

		if not state.Elasped then
			state.Elasped = 0
		end

		local v2 = state.Elasped % 3 / 3
		local lerped = UDim2.fromScale(-1, -1):Lerp(UDim2.fromScale(2, 2), v2)

		state.Background.ImageLabel.Position = lerped
		state.Elasped += math.min(p, 1 / 60)
	end
}