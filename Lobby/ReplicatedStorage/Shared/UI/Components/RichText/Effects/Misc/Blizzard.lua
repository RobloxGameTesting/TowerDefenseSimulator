local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Blizzard = {}
Blizzard.DesiredType = "Word"
Blizzard.Particle = "Blizzard"

function Blizzard:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(197, 222, 255)),
		ColorSequenceKeypoint.new(0.472, Color3.fromRGB(189, 240, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(197, 222, 255))
	})
end

function Blizzard:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Rotation = 45, Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(112, 147, 200), Thickness = 4, Parent = parent })

	return true
end

return Blizzard