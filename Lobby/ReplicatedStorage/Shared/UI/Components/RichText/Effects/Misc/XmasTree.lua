local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	DesiredType = "Word",
	render = function(state): boolean
		local v = state.container:Get()

		if v == state.root then
			v = state.labels:Get()[1]
		end

		local stroke = state.Stroke == true

		for _, parent in ipairs(state.labels:Get()) do
			parent.TextColor3 = Color3.fromRGB(37, 111, 0)

			if not stroke then
				Create("UIStroke", {
					Name = "UIStroke",
					Color = Color3.fromRGB(2, 98, 0),
					Thickness = 4,
					Transparency = 0.84,
					Parent = parent
				})
			end
		end

		if not stroke then
			state.Stroke = true
		end

		if not state.Background then
			state.Background = Create("ImageLabel", {
				Name = "ImageLabel",
				Image = "rbxassetid://15381292749",
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = v.Position,
				Size = v.Size,
				AnchorPoint = v.AnchorPoint,
				ZIndex = -1,
				Parent = v.Parent,
				[Children] = { Create("UICorner", { Name = "UICorner" }) }
			})
		end

		return true
	end
}