local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local CurrentCamera = workspace.CurrentCamera
local DeepSea = {}
DeepSea.DesiredType = "Word"
DeepSea.Particle = "DeepSea"

function DeepSea:getColor()
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 9, 35)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))
	})
end

function DeepSea:onCreate()
	local adornee = self.adornee

	if not adornee then
		return
	end

	local child = Players:FindFirstChild(adornee.Name)

	if not child then
		return
	end

	local root = adornee:FindFirstChild("Root")

	if not root then
		return
	end

	local ground = adornee:FindFirstChild("Ground")

	if not ground then
		return
	end

	local up = adornee:FindFirstChild("Up")

	if not up then
		return
	end

	self._rootAttach = root
	self._groundAttach = ground
	self._upAttach = up
	self._upHeight = up.CFrame.Y

	self._groundAttach.Beam.Attachment0 = self._groundAttach
	self._groundAttach.Beam.Attachment1 = self._upAttach

	self._player = child
end

function DeepSea:render()
	local parent = self.labels:Get()[1]

	if not self.created then
		parent.TextColor3 = Color3.fromRGB(255, 255, 255)

		Create("UIGradient", { Color = self:getColor(), Rotation = -90, Parent = parent })

		Create("UIStroke", { Color = Color3.fromRGB(174, 0, 190), Thickness = 3, Parent = parent })

		task.defer(function()
			self:onCreate()
		end)

		self.created = true
	end

	if self._rootAttach then
		self._rootAttach.WorldCFrame = CFrame.new(self._rootAttach.Parent.Position - Vector3.new(0, 3, 0)) * CFrame.Angles(0, 3.141592653589793, 0)
	end

	if self._groundAttach and self._rootAttach then
		self._groundAttach.WorldCFrame = self._groundAttach.WorldCFrame - Vector3.new(0, 3, 0)
	end
end

return DeepSea