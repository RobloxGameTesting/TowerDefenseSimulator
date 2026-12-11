local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Crab = {}
Crab.DesiredType = "Word"
Crab.Particle = "Crab"

function Crab:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 166, 106)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 60, 34))
	})
end

function Crab:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = -90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(112, 119, 239),
		Thickness = 2,
		Transparency = 0.28,
		Parent = parent
	})

	return true
end

return Crab