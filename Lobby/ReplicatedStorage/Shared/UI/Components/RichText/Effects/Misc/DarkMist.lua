local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local DarkMist = {}
DarkMist.DesiredType = "Word"
DarkMist.Particle = "DarkMist"

function DarkMist:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(222, 0, 238)),
		ColorSequenceKeypoint.new(0.256, Color3.fromRGB(99, 0, 220)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(1, 11, 0))
	})
end

function DarkMist:render(): boolean
	local _props = self.props
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0.1, 0),
			Parent = parent
		})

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

return DarkMist