local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local DuckyBath = {}
DuckyBath.DesiredType = "Word"
DuckyBath.Particle = "DuckyBath"

function DuckyBath:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 140, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 235, 82))
	})
end

function DuckyBath:render()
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
			Color = Color3.fromRGB(255, 162, 0),
			Thickness = 3,
			Parent = parent
		})

		self.created = true
	end

	if self.adornee then
		return true
	end
end

return DuckyBath