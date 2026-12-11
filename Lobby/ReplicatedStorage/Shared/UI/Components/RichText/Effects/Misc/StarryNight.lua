local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local StarryNight = {}
StarryNight.DesiredType = "Word"
StarryNight.Particle = "StarryNight"

function StarryNight:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 36, 76)),
		ColorSequenceKeypoint.new(0.199, Color3.fromRGB(214, 49, 184)),
		ColorSequenceKeypoint.new(0.322, Color3.fromRGB(149, 50, 249)),
		ColorSequenceKeypoint.new(0.626, Color3.fromRGB(29, 126, 211)),
		ColorSequenceKeypoint.new(0.701, Color3.fromRGB(53, 184, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 36, 76))
	})
end

function StarryNight:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Rotation = 45, Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(81, 35, 147), Thickness = 4, Parent = parent })

	return true
end

return StarryNight