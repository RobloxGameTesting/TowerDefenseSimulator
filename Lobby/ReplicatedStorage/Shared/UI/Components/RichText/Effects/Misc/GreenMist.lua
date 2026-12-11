local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GreenMist = {}
GreenMist.DesiredType = "Word"
GreenMist.Particle = "GreenMist"

function GreenMist:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 238, 147)),
		ColorSequenceKeypoint.new(0.0813, Color3.fromRGB(0, 220, 135)),
		ColorSequenceKeypoint.new(0.09, Color3.fromRGB(125, 196, 216)),
		ColorSequenceKeypoint.new(0.559, Color3.fromRGB(5, 109, 67)),
		ColorSequenceKeypoint.new(0.587, Color3.fromRGB(1, 105, 61)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(1, 11, 0))
	})
end

function GreenMist:render(): boolean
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

return GreenMist