local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Cultist = {}
Cultist.DesiredType = "Word"
Cultist.Particle = "CultistRunes"

function Cultist:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 3, 27)),
		ColorSequenceKeypoint.new(0.168, Color3.fromRGB(14, 10, 36)),
		ColorSequenceKeypoint.new(0.366, Color3.fromRGB(43, 22, 105)),
		ColorSequenceKeypoint.new(0.664, Color3.fromRGB(173, 27, 236)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(253, 192, 255))
	})
end

function Cultist:render(): boolean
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
		Rotation = 90,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(112, 145, 143),
		Thickness = 3,
		Parent = parent
	})

	return true
end

function Cultist.cleanUp(p)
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

return Cultist