local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Snowman = {}
Snowman.DesiredType = "Word"
Snowman.Particle = "Snowman"

function Snowman:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 148, 255))
	})
end

function Snowman:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Snow.Attachment0 = adornee["1"]
	adornee["1"].Snow.Attachment1 = adornee["2"]

	adornee["3"].Water.Attachment0 = adornee["3"]
	adornee["3"].Water.Attachment1 = adornee["4"]

	adornee["5"].Snowman.Attachment0 = adornee["5"]
	adornee["5"].Snowman.Attachment1 = adornee["6"]
end

function Snowman:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.new(1, 1, 1)
	end

	Create("UIGradient", { Rotation = 90, Color = self:getColor(), Parent = parent })

	Create("UIStroke", { Color = Color3.fromRGB(112, 147, 200), Thickness = 4, Parent = parent })

	task.defer(function()
		self:onCreate()
	end)

	return true
end

return Snowman