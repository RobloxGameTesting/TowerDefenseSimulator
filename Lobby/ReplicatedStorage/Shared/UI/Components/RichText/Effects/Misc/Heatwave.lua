local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Heatwave = {}
Heatwave.DesiredType = "Word"
Heatwave.Particle = "Heatwave"

function Heatwave:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 0, 0)),
		ColorSequenceKeypoint.new(0.0898, Color3.fromRGB(62, 15, 0)),
		ColorSequenceKeypoint.new(0.283, Color3.fromRGB(235, 55, 0)),
		ColorSequenceKeypoint.new(0.62, Color3.fromRGB(216, 133, 0)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(249, 212, 0))
	})
end

function Heatwave:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Beam.Attachment0 = adornee["1"]
	adornee["1"].Beam.Attachment1 = adornee["2"]
end

function Heatwave:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Color = self:getColor(),
		Offset = Vector2.new(0.2, 0),
		Rotation = -79,
		Parent = parent
	})

	Create("UIStroke", { Color = Color3.fromRGB(21, 0, 0), Thickness = 3, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return Heatwave