local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Bewitched = {}
Bewitched.DesiredType = "Word"
Bewitched.Particle = "Bewitched"

function Bewitched:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 202, 0)),
		ColorSequenceKeypoint.new(0.154, Color3.fromRGB(222, 128, 30)),
		ColorSequenceKeypoint.new(0.381, Color3.fromRGB(184, 84, 102)),
		ColorSequenceKeypoint.new(0.792, Color3.fromRGB(115, 5, 230)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(58, 0, 106))
	})
end

function Bewitched:render(): boolean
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

return Bewitched