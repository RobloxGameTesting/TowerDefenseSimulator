local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local CurrentCamera = workspace.CurrentCamera
local KorbloxHunter = {}
KorbloxHunter.DesiredType = "Word"
KorbloxHunter.Particle = "KorbloxHunter"

function KorbloxHunter:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 3, 27)),
		ColorSequenceKeypoint.new(0.168, Color3.fromRGB(14, 10, 36)),
		ColorSequenceKeypoint.new(0.405, Color3.fromRGB(29, 63, 105)),
		ColorSequenceKeypoint.new(0.664, Color3.fromRGB(41, 136, 201)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(193, 245, 255))
	})
end

function KorbloxHunter:onCreate()
	local v = self.labels:Get()
	local stroke = self.stroke

	for _, parent in ipairs(v) do
		if stroke then
			continue
		end

		parent.TextColor3 = Color3.new(1, 1, 1)

		Create("UIGradient", {
			Color = self:getColor(),
			Offset = Vector2.new(0.3, 0),
			Rotation = -83,
			Parent = parent
		})

		Create("UIStroke", {
			Color = Color3.fromRGB(107, 71, 0),
			Thickness = 4,
			Transparency = 0.5,
			Parent = parent
		})
	end

	self.stroke = true

	local adornee = self.adornee

	if not adornee then
		return
	end

	local root = adornee:WaitForChild("Root")
	self.rootAttachment = root

	local core = root:WaitForChild("Core")

	for _, beam in ipairs(core:GetChildren()) do
		if beam:IsA("Beam") then
			beam.Attachment0 = core
		end
	end

	core.Beam2.Attachment1 = root:FindFirstChild("Top3")
	core.BigCoreBeam.Attachment1 = root:FindFirstChild("Top2")
	core.FarkMainBeam.Attachment1 = root:FindFirstChild("Top1")
	core.PitchBlack1.Attachment1 = root:FindFirstChild("BlackTop1")
	core.Sidebeam2.Attachment1 = root:FindFirstChild("Up")
end

function KorbloxHunter:render()
	if not self.created then
		self.created = true

		task.defer(function()
			self:onCreate()
		end)
	end

	if self.rootAttachment then
		local position = self.rootAttachment.Parent.Position
		local position2 = CurrentCamera.CFrame.Position
		self.rootAttachment.WorldCFrame = CFrame.lookAt(position, (Vector3.new(position2.X, position.Y, position2.Z)))
	end
end

return KorbloxHunter