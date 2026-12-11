local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Bubbles = {}
Bubbles.DesiredType = "Word"
Bubbles.Particle = "Bubbles"

function Bubbles:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(138, 220, 255)),
		ColorSequenceKeypoint.new(0.0692, Color3.fromRGB(194, 212, 255)),
		ColorSequenceKeypoint.new(0.254, Color3.fromRGB(38, 166, 252)),
		ColorSequenceKeypoint.new(0.839, Color3.fromRGB(133, 93, 244)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 234))
	})
end

function Bubbles:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
		v.Font = Enum.Font.FredokaOne
	end

	Create("UIGradient", {
		Name = "UIGradient",
		Color = self:getColor(),
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(112, 119, 239),
		Thickness = 2,
		Transparency = 0.28,
		Parent = parent
	})

	return true
end

function Bubbles.cleanUp(p)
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

return Bubbles