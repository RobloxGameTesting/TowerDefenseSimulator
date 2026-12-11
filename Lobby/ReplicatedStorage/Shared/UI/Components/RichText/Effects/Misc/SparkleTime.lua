local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local SparkleTime = {}
SparkleTime.DesiredType = "Word"
SparkleTime.Particle = "Sparkletime"

function SparkleTime:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 255)),
		ColorSequenceKeypoint.new(0.35, Color3.fromRGB(76, 255, 228)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(211, 255, 255)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(67, 133, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 176, 255))
	})
end

function SparkleTime:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

	Create("UIStroke", {
		Color = Color3.fromRGB(0, 0, 0),
		Thickness = 4,
		Transparency = 0.5,
		Parent = parent
	})

	return true
end

return SparkleTime