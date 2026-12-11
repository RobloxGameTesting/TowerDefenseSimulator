local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Giftbearer = {}
Giftbearer.DesiredType = "Word"
Giftbearer.Particle = "Giftbearer"

function Giftbearer:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 235, 175)),
		ColorSequenceKeypoint.new(0.396, Color3.fromRGB(255, 126, 94)),
		ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.637, Color3.fromRGB(255, 255, 175)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 169, 111))
	})
end

function Giftbearer:render(): boolean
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
		Color = Color3.fromRGB(255, 167, 60),
		Thickness = 3,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Giftbearer:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee["1"].Ribbons.Attachment0 = adornee["1"]
	adornee["1"].Ribbons.Attachment1 = adornee["2"]

	adornee["3"].Ribbons.Attachment0 = adornee["3"]
	adornee["3"].Ribbons.Attachment1 = adornee["4"]
end

function Giftbearer.cleanUp(p)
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

return Giftbearer