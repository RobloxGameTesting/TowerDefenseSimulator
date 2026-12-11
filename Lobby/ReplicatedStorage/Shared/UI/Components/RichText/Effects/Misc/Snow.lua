local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Snow = {}
Snow.DesiredType = "Word"
Snow.Particle = "SnowDay"

function Snow:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(115, 148, 255))
	})
end

function Snow:render(): boolean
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
		Color = Color3.fromRGB(112, 147, 200),
		Thickness = 4,
		Parent = parent
	})

	task.defer(function()
		self:onCreate()
	end)

	return true
end

function Snow:onCreate()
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

	adornee.WindStart.Wind.Attachment0 = adornee.WindStart
	adornee.WindStart.Wind.Attachment1 = adornee.WindEnd
end

function Snow.cleanUp(p)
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

return Snow