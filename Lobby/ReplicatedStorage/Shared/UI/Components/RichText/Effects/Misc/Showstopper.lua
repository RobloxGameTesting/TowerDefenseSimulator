local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Showstopper = {}
Showstopper.DesiredType = "Word"
Showstopper.Particle = "Showstopper"

function Showstopper:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(204, 72, 72))
	})
end

function Showstopper:render(): boolean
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
		Thickness = 4,
		Parent = parent
	})

	return true
end

function Showstopper.cleanUp(p)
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

return Showstopper