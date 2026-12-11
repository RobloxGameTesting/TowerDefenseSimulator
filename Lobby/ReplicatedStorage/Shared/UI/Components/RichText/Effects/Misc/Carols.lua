local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Carols = {}
Carols.DesiredType = "Word"
Carols.Particle = "Carols"

function Carols:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(238, 96, 24)),
		ColorSequenceKeypoint.new(0.501, Color3.fromRGB(238, 185, 94)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 96, 24))
	})
end

function Carols:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
	end

	Create("UIGradient", {
		Name = "UIGradient",
		Color = self:getColor(),
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(162, 134, 202),
		Thickness = 3,
		Transparency = 0.1,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Carols:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	for _, beam in adornee["1"]:GetChildren() do
		if not beam:IsA("Beam") then
			continue
		end

		beam.Attachment0 = adornee["1"]
		beam.Attachment1 = adornee["2"]
	end
end

function Carols.cleanUp(p)
	local adornee = p.adornee

	if not adornee then
		return
	end

	for _, attachment in adornee:GetChildren() do
		if attachment:IsA("Attachment") then
			attachment:Destroy()
		end
	end
end

return Carols