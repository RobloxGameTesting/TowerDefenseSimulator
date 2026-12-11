local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Dark = {}
Dark.DesiredType = "Word"
Dark.Particle = "DarkFrost"

function Dark:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.266, Color3.fromRGB(96, 181, 255)),
		ColorSequenceKeypoint.new(0.498, Color3.fromRGB(194, 246, 255)),
		ColorSequenceKeypoint.new(0.701, Color3.fromRGB(37, 254, 127)),
		ColorSequenceKeypoint.new(0.789, Color3.fromRGB(121, 193, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 81, 9))
	})
end

function Dark:render(): boolean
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

	return true
end

function Dark.cleanUp(p)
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

return Dark