local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local JellyBeans = {}
JellyBeans.DesiredType = "Word"
JellyBeans.Particle = "JellyBeans"

function JellyBeans:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 26, 106)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(123, 96, 255))
	})
end

function JellyBeans:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", { Color = self:getColor(), Parent = parent, Rotation = 99 })

		Create("UIStroke", {
			Name = "UIStroke",
			Color = Color3.fromRGB(145, 98, 135),
			Thickness = 3,
			Parent = parent
		})

		self.created = true
	end

	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].GlowBeam.Attachment0 = adornee["1"]
	adornee["1"].GlowBeam.Attachment1 = adornee["2"]

	return true
end

return JellyBeans