local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local BunnyEars = {}
BunnyEars.DesiredType = "Word"
BunnyEars.Particle = "BunnyEars"

function BunnyEars:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.471, Color3.fromRGB(241, 208, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
	})
end

function BunnyEars:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", { Color = self:getColor(), Parent = parent })

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(134, 70, 126),
			Thickness = 3,
			Transparency = 0.4,
			Parent = parent
		})

		self.created = true
	end

	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Beam.Attachment0 = adornee["1"]
	adornee["1"].Beam.Attachment1 = adornee["2"]

	return true
end

return BunnyEars