local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Aurora = {}
Aurora.DesiredType = "Word"
Aurora.Particle = "Aurora"

function Aurora:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(106, 0, 255)),
		ColorSequenceKeypoint.new(0.25, Color3.fromRGB(238, 0, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 157)),
		ColorSequenceKeypoint.new(0.75, Color3.fromRGB(238, 0, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(106, 0, 255))
	})
end

function Aurora:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local root = adornee:FindFirstChild("Root")

	if not root then
		return
	end

	self.rootAttachment = root

	root["1"].Beam.Attachment0 = root["1"]
	root["1"].Beam.Attachment1 = root["2"]

	root["3"].Beam.Attachment0 = root["3"]
	root["3"].Beam.Attachment1 = root["4"]

	root["5"].Beam.Attachment0 = root["5"]
	root["5"].Beam.Attachment1 = root["6"]
end

function Aurora:render()
	local parent = self.container:Get()

	if parent == self.root then
		parent = self.labels:Get()[1]
	end

	if not self.created then
		for _, v in ipairs(self.labels:Get()) do
			v.TextColor3 = Color3.new(1, 1, 1)
		end

		Create("UIGradient", { Color = self:getColor(), Parent = parent })

		Create("UIStroke", { Color = Color3.fromRGB(81, 35, 147), Thickness = 4, Parent = parent })

		task.defer(function()
			self:onCreate()
		end)
	end

	if self.rootAttachment then
		self.rootAttachment.WorldCFrame = CFrame.new(self.rootAttachment.Parent.Position) * CFrame.Angles(0, 3.141592653589793, 0)
	end

	self.created = true
end

return Aurora