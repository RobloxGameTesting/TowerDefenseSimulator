local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

return {
	DesiredType = "Word",
	Particle = "Frozen",
	render = function(state, p: number)
		local parent = state.container:Get()

		if parent == state.root then
			parent = state.labels:Get()[1]
		end

		local stroke = state.Stroke == true

		for _, parent2 in ipairs(state.labels:Get()) do
			parent2.TextColor3 = Color3.fromRGB(185, 243, 255)

			if not stroke then
				Create("UIStroke", {
					Name = "UIStroke",
					Color = Color3.fromRGB(185, 243, 255),
					Thickness = 4,
					Transparency = 0.84,
					Parent = parent2
				})
			end
		end

		if not stroke then
			state.Stroke = true
		end

		if not state.Background then
			state.Background = Create("ImageLabel", {
				Name = "ImageLabel",
				Image = "rbxassetid://9039076279",
				ImageColor3 = Color3.fromRGB(230, 235, 255),
				ImageTransparency = 0.68,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0, -10, 0.5, 0),
				Size = UDim2.new(1, 20, 0.8, 0),
				ZIndex = -1,
				Parent = parent,
				[Children] = { Create("UICorner", { Name = "UICorner" }) }
			})
		end

		if not state.Shimmer then
			state.Shimmer = Create("Frame", {
				Name = "Shimmer",
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0, -10, 0.5, 0),
				Size = UDim2.new(1, 20, 0.8, 0),
				ZIndex = 3,
				Parent = parent,
				[Children] = { Create("UICorner", { Name = "UICorner" }) }
			})

			state.ShimmerGradient = Create("UIGradient", {
				Name = "UIGradient",
				Offset = Vector2.new(-0.8, 0),
				Rotation = 45,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.302, 1),
					NumberSequenceKeypoint.new(0.419, 0.5),
					NumberSequenceKeypoint.new(0.502, 0.512),
					NumberSequenceKeypoint.new(0.592, 0.5),
					NumberSequenceKeypoint.new(0.7, 1),
					NumberSequenceKeypoint.new(1, 1)
				}),
				Parent = state.Shimmer
			})
		end

		if not state.Elapsed then
			state.Elapsed = 0
		end

		if state.Elapsed > 2 then
			state.Elapsed = 0

			state.ShimmerGradient.Offset = Vector2.new(0.8, 0)

			TweenService:Create(state.ShimmerGradient, TweenInfo.new(1), {
				Offset = Vector2.new(-0.8, 0)
			}):Play()
		end

		state.Elapsed += math.min(p, 1 / 60)
	end
}