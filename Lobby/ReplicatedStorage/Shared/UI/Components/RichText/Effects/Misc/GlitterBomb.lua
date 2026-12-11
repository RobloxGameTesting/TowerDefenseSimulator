local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GlitterBomb = {}
GlitterBomb.DesiredType = "Word"
GlitterBomb.Particle = "GlitterBomb"

function GlitterBomb:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 32, 244)),
		ColorSequenceKeypoint.new(0.128, Color3.fromRGB(252, 102, 246)),
		ColorSequenceKeypoint.new(0.315, Color3.fromRGB(237, 16, 253)),
		ColorSequenceKeypoint.new(0.488, Color3.fromRGB(255, 120, 244)),
		ColorSequenceKeypoint.new(0.618, Color3.fromRGB(235, 4, 255)),
		ColorSequenceKeypoint.new(0.68, Color3.fromRGB(255, 108, 244)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(234, 0, 255))
	})
end

function GlitterBomb:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		local v = self.labels:Get()

		for _, v2 in ipairs(v) do
			v2.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0.3, 0),
			Rotation = 0,
			Parent = parent
		})

		Create("UIStroke", {
			Color = Color3.fromRGB(89, 0, 153),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})
	end

	self.created = true
end

return GlitterBomb