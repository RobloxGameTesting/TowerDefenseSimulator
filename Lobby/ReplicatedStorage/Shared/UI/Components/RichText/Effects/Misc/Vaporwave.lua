local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Vaporwave = {}
Vaporwave.DesiredType = "Word"
Vaporwave.Particle = "Vaporwave"

function Vaporwave:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 0, 189)),
		ColorSequenceKeypoint.new(0.166, Color3.fromRGB(65, 0, 255)),
		ColorSequenceKeypoint.new(0.377, Color3.fromRGB(251, 0, 242)),
		ColorSequenceKeypoint.new(0.59, Color3.fromRGB(255, 0, 115)),
		ColorSequenceKeypoint.new(0.716, Color3.fromRGB(255, 116, 11)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 238, 0))
	})
end

function Vaporwave:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, beam in adornee.SunBottom:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.SunBottom
		beam.Attachment1 = adornee.SunTop
	end

	for _, beam in adornee.GridBottom:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee.SunBottom
		beam.Attachment1 = adornee.SunTop
	end
end

function Vaporwave:render(): boolean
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
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", { Color = Color3.fromRGB(0, 81, 65), Thickness = 4, Transparency = 0.5 })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return Vaporwave