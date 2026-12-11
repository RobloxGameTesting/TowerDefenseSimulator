local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local PastelWaves = {}
PastelWaves.DesiredType = "Word"
PastelWaves.Particle = "PastelWaves"

function PastelWaves:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(153, 224, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 162, 195))
	})
end

function PastelWaves:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee.Waves0.Beam.Attachment0 = adornee.Waves0
	adornee.Waves2.Beam.Attachment0 = adornee.Waves2
	adornee.Waves4.Beam.Attachment0 = adornee.Waves4
	adornee.Waves6.Beam.Attachment0 = adornee.Waves6

	adornee.Waves0.Beam.Attachment1 = adornee.Waves1
	adornee.Waves2.Beam.Attachment1 = adornee.Waves3
	adornee.Waves4.Beam.Attachment1 = adornee.Waves5
	adornee.Waves6.Beam.Attachment1 = adornee.Waves7
end

function PastelWaves:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", { Color = self:getColor(), Rotation = -27, Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(145, 98, 135), Thickness = 3, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return PastelWaves