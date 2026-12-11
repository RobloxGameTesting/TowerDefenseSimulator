local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local CherryBlossom = {}
CherryBlossom.DesiredType = "Word"
CherryBlossom.Particle = "CherryBlossom"

function CherryBlossom:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 67, 164)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 144, 255))
	})
end

function CherryBlossom:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in self.labels:Get() do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = -27,
			Parent = parent
		})

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(145, 98, 135),
			Thickness = 4,
			Parent = parent
		})

		self.created = true
	end

	if self.adornee then
		return true
	end
end

return CherryBlossom