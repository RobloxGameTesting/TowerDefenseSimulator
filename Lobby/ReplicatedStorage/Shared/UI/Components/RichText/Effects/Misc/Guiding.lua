local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Guiding = {}
Guiding.DesiredType = "Word"
Guiding.Particle = "GuidingStar"

function Guiding:getColor()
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

function Guiding:render(): boolean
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
		Color = Color3.fromRGB(81, 35, 147),
		Thickness = 4,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Guiding:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].aurora.Attachment0 = adornee["1"]
	adornee["1"].aurora.Attachment1 = adornee["2"]

	adornee["3"].aurora.Attachment0 = adornee["3"]
	adornee["3"].aurora.Attachment1 = adornee["4"]

	adornee["5"].aurora.Attachment0 = adornee["5"]
	adornee["5"].aurora.Attachment1 = adornee.Star6

	adornee.Attachment.Beam1.Attachment0 = adornee.Attachment
	adornee.Attachment.Beam1.Attachment1 = adornee.Star1

	adornee.Attachment.Beam2.Attachment0 = adornee.Attachment
	adornee.Attachment.Beam2.Attachment1 = adornee.Star3

	adornee.Star2.Beam.Attachment0 = adornee.Star2
	adornee.Star2.Beam.Attachment1 = adornee.Attachment

	adornee.Star3.Beam1.Attachment0 = adornee.Star3
	adornee.Star3.Beam1.Attachment1 = adornee.Star6
	adornee.Star3.Beam2.Attachment0 = adornee.Star3
	adornee.Star3.Beam2.Attachment1 = adornee.Star4

	adornee.Star4.Beam.Attachment0 = adornee.Star4
	adornee.Star4.Beam.Attachment1 = adornee.Star5
end

function Guiding.cleanUp(p)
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

return Guiding