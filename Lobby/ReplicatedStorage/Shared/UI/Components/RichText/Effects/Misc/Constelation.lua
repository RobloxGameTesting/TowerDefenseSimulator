local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Constelation = {}
Constelation.DesiredType = "Word"
Constelation.Particle = "Constelation"

function Constelation:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(106, 0, 255)),
		ColorSequenceKeypoint.new(0.152, Color3.fromRGB(238, 0, 255)),
		ColorSequenceKeypoint.new(0.4, Color3.fromRGB(253, 159, 29)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 214, 144)),
		ColorSequenceKeypoint.new(0.606, Color3.fromRGB(254, 164, 21)),
		ColorSequenceKeypoint.new(0.901, Color3.fromRGB(238, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(106, 0, 255))
	})
end

function Constelation:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, beam in adornee:GetDescendants() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = beam.Parent
		beam.Attachment1 = adornee:FindFirstChild(beam.Name)
	end
end

function Constelation:render(): boolean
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

return Constelation