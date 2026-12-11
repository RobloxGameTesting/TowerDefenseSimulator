local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GraveDigger = {}
GraveDigger.DesiredType = "Word"
GraveDigger.Particle = "Gravedigger"

function GraveDigger:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(173, 173, 173)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(92, 106, 88)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 44, 9))
	})
end

function GraveDigger:render(): boolean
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

return GraveDigger