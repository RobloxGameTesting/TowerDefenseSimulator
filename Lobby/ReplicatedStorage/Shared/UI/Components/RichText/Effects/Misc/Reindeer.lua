local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Reindeer = {}
Reindeer.DesiredType = "Word"
Reindeer.Particle = "Reindeer"

function Reindeer:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(43, 19, 6)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(202, 98, 13)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(43, 19, 6))
	})
end

function Reindeer:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Beam.Attachment0 = adornee["1"]
	adornee["1"].Beam.Attachment1 = adornee["2"]
end

function Reindeer:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Thickness = 4, Transparency = 0.5, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return Reindeer