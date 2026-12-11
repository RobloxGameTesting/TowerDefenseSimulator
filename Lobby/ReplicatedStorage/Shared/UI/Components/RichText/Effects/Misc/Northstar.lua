local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Northstar = {}
Northstar.DesiredType = "Word"
Northstar.Particle = "Northstar"

function Northstar:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(2, 0, 49)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(0, 39, 89)),
		ColorSequenceKeypoint.new(0.412, Color3.fromRGB(0, 225, 148)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(178, 222, 255)),
		ColorSequenceKeypoint.new(0.587, Color3.fromRGB(0, 233, 150)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(0, 39, 89)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 0, 49))
	})
end

function Northstar:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, v in { "BeamDarkSwirls", "CoreSwirl1", "CoreSwirl2" } do
		adornee.Attachment1[v].Attachment0 = adornee.Attachment1
		adornee.Attachment1[v].Attachment1 = adornee.Attachment2
	end

	adornee["1"].Beam.Attachment0 = adornee["1"]
	adornee["1"].Beam.Attachment1 = adornee["2"]
end

function Northstar:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(81, 35, 147), Thickness = 4, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return Northstar