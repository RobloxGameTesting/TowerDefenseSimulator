local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local SpringRain = {}
SpringRain.DesiredType = "Word"
SpringRain.Particle = "SpringRain"

function SpringRain:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(178, 195, 255)),
		ColorSequenceKeypoint.new(0.815199, Color3.fromRGB(241, 184, 70)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 251, 142))
	})
end

function SpringRain:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", {
			Name = "UIGradient",
			Color = self:getColor(),
			Rotation = -55,
			Parent = parent
		})

		Create("UIStroke", { Color = Color3.fromRGB(112, 145, 143), Thickness = 3, Parent = parent })

		self.created = true
	end

	if self.adornee then
		return true
	end
end

return SpringRain