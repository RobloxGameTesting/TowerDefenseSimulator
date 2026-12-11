local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local Children = Create.Children

local random = Random.new()
return {
	DesiredType = "Word",
	Particle = "Classic",
	render = function(data): boolean
		local parent = data.container:Get()

		if parent == data.root then
			parent = data.labels:Get()[1]
		end

		for _, v in ipairs(data.labels:Get()) do
			v.TextColor3 = Color3.fromRGB(255, 255, 255)
		end

		local basePart = parent:FindFirstAncestorWhichIsA("BasePart")

		local forceField = basePart and basePart:FindFirstChild("ForceField", true)

		if forceField then
			forceField:Emit(1)
		end

		if basePart then
			local create = Create("Frame", {
				Name = "Frame",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, 12),
				Size = UDim2.fromOffset(250, 15),
				Parent = parent,
				[Children] = { Create("UIGradient", {
						Name = "UIGradient",
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(128, 255, 69)),
							ColorSequenceKeypoint.new(0.5, Color3.fromRGB(128, 255, 69)),
							ColorSequenceKeypoint.new(0.501, Color3.fromRGB(252, 3, 0)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
						}),
						Offset = Vector2.new(0.2, 0)
					}) }
			})

			task.spawn(function()
				while create:IsDescendantOf(game) do
					local v = random:NextInteger(0, 100) / 100

					if v < 0.1 then
						Create("Sound", {
							Volume = 0.5,
							SoundId = "rbxassetid://17564423313",
							PlayOnRemove = true,
							Parent = basePart
						}):Destroy()
					end

					create.UIGradient.Offset = Vector2.new(v - 0.5, 0)
					task.wait(math.random(1, 4))
				end
			end)
		end

		Create("UIStroke", { Color = Color3.fromRGB(255, 38, 0), Thickness = 4, Parent = parent })

		return true
	end
}