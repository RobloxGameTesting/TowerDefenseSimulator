local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Shrimp = {}
Shrimp.DesiredType = "Word"
Shrimp.Particle = "Shrimp"

function Shrimp:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 166, 106)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 202, 202))
	})
end

function Shrimp:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = -90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(239, 138, 92),
		Thickness = 4,
		Transparency = 0.28,
		Parent = parent
	})

	return true
end

return Shrimp