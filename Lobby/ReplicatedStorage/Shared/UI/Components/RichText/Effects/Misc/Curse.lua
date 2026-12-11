local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Curse = {}
Curse.DesiredType = "Word"
Curse.Particle = "Curse"

function Curse:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(1, 0, 26)),
		ColorSequenceKeypoint.new(0.09, Color3.fromRGB(216, 0, 86)),
		ColorSequenceKeypoint.new(0.436, Color3.fromRGB(80, 0, 68)),
		ColorSequenceKeypoint.new(0.595, Color3.fromRGB(42, 0, 62)),
		ColorSequenceKeypoint.new(0.76, Color3.fromRGB(10, 0, 58)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(1, 11, 0))
	})
end

function Curse:render(): boolean
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", { Color = self:getColor(), Rotation = 90, Parent = parent })

		Create("UIStroke", {
			Color = Color3.fromRGB(0, 81, 65),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})
	end

	self.stroke = true

	if not self.created then
		self.created = true
	end

	return true
end

return Curse