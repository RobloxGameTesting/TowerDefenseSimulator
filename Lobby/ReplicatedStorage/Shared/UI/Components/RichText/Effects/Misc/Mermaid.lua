local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Mermaid = {}
Mermaid.DesiredType = "Word"
Mermaid.Particle = "Mermaid"

function Mermaid:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 3, 27)),
		ColorSequenceKeypoint.new(0.161, Color3.fromRGB(9, 82, 218)),
		ColorSequenceKeypoint.new(0.439, Color3.fromRGB(57, 234, 222)),
		ColorSequenceKeypoint.new(0.753, Color3.fromRGB(210, 72, 220)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 205, 248))
	})
end

function Mermaid:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	adornee.Bubbles1.Beam.Attachment0 = adornee.Bubbles1
	adornee.Bubbles1.Beam.Attachment1 = adornee.Bubbles2
end

function Mermaid:render(): boolean
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	for _, v in ipairs(self.labels:Get()) do
		v.TextColor3 = Color3.fromRGB(255, 255, 255)
		v.Font = Enum.Font.IndieFlower
	end

	Create("UIGradient", {
		Name = "UIGradient",
		Color = self:getColor(),
		Rotation = -90,
		Parent = parent
	})

	Create("UIStroke", {
		Name = "UIStroke",
		Color = Color3.fromRGB(112, 145, 143),
		Thickness = 3,
		Parent = parent
	})

	if not self.created then
		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end

	return true
end

function Mermaid.cleanUp(p)
	local adornee = p.adornee

	if not adornee then
		return
	end

	local bubbles1 = adornee:FindFirstChild("Bubbles1")
	local bubbles2 = adornee:FindFirstChild("Bubbles2")

	if bubbles1 then
		bubbles1:Destroy()
	end

	if bubbles2 then
		bubbles2:Destroy()
	end
end

return Mermaid