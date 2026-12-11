local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Tropical = {}
Tropical.DesiredType = "Word"
Tropical.Particle = "Tropical"

function Tropical:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 29, 38)),
		ColorSequenceKeypoint.new(0.272, Color3.fromRGB(7, 119, 1)),
		ColorSequenceKeypoint.new(0.882, Color3.fromRGB(160, 246, 13)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(224, 255, 120))
	})
end

function Tropical:render()
	local parent = self.labels:Get()[1]

	if not self.created then
		parent.TextColor3 = Color3.fromRGB(255, 255, 255)

		Create("UIGradient", { Color = self:getColor(), Rotation = 180, Parent = parent })

		Create("UIStroke", { Color = Color3.fromRGB(130, 130, 0), Thickness = 3, Parent = parent })

		self.created = true
	end
end

return Tropical