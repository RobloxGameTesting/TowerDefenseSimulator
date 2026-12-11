local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local WinterBlessing = {}
WinterBlessing.DesiredType = "Word"
WinterBlessing.Particle = "WinterBlessing"

function WinterBlessing:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.266, Color3.fromRGB(96, 181, 255)),
		ColorSequenceKeypoint.new(0.498, Color3.fromRGB(194, 246, 255)),
		ColorSequenceKeypoint.new(0.701, Color3.fromRGB(37, 254, 127)),
		ColorSequenceKeypoint.new(0.789, Color3.fromRGB(121, 193, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 81, 9))
	})
end

function WinterBlessing:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = -90, Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(112, 147, 200), Thickness = 4, Parent = parent })

	return true
end

return WinterBlessing