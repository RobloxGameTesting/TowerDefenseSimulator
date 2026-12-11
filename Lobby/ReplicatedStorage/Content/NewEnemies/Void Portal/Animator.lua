local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
	local create = Create("Sound", {
		Name = "SummonPortal",
		SoundId = "rbxassetid://126646478103778",
		Volume = 0.75,
		Parent = self.Model.PrimaryPart
	})

	local v = { value = 0.001 }

	self:Delay(0.2, function()
		create:Play()
		spr.target(v, 0.2, 1, { value = 1 })
	end)

	self.Maid:Mark(RunService.Heartbeat:Connect(function()
		self.Model:ScaleTo(v.value)
	end))

	local scalar = self.Path:GetScalar(self.PathDistance + 1)
	self.Model.PrimaryPart.CFrame = CFrame.new(
		self.Model.PrimaryPart.Position,
		scalar * Vector3.new(1, 0, 1) + Vector3.new(0, 1, 0) * self.Model.PrimaryPart.Position.Y
	)

	self.Executables = {}
end

return Animator