local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}

	local beamVFX = self.Model.BeamVFX
	local beam2 = self.Model.Beam.Value

	local function clearBeams() -- 2 equivalent calls inferred from this helper
		if self._beams then
			for _, beam in self._beams do
				beam.clean()
			end

			self._beams = nil
		end
	end

	local function createBeam(attachment, position)
		local clone = beamVFX:Clone()
		local rigidConstraint = Instance.new("RigidConstraint")

		rigidConstraint.Attachment0 = attachment
		rigidConstraint.Attachment1 = clone.Start.Start
		rigidConstraint.Parent = clone.Start

		clone.Start.Anchored = false
		clone.End.End.WorldCFrame = CFrame.new(position)
		clone.Parent = workspace.Trash

		EmitterManager.toggle(clone, true)

		return {
			clean = function()
				EmitterManager.toggle(clone, false)
				task.delay(1, function()
					clone:Destroy()
				end)
			end,
			beam = beam2
		}
	end

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Maid:Mark(clearBeams)

	self.Executables = {
		Beam = function(instance, instance2)
			self:Face(instance.PrimaryPart.Position, TweenInfo.new(0.6), true)

			self._animations.Charge:Play()
			self._animations.Loop:Play()

			self:Delay(0.14)
			clearBeams() -- inferred equivalent call
			self._beams = {}
			table.insert(self._beams, createBeam(beam2, instance.PrimaryPart.Position))

			self:Delay(1, function()
				if instance2.Parent then
					if not instance.PrimaryPart:FindFirstChild("AccelAttachment") then
						local accelAttachment = Instance.new("Attachment")
						accelAttachment.Parent = instance.PrimaryPart
						accelAttachment.Name = "AccelAttachment"
					end

					table.insert(
						self._beams,
						createBeam(instance.PrimaryPart.AccelAttachment, instance2.PrimaryPart.Position)
					)
				end
			end)
		end,
		StopBeams = function()
			self._animations.Loop:Stop()
			self._animations.Charge:Stop()
			self._animations.Outro:Play()
			clearBeams() -- inferred equivalent call
		end
	}
end

return Animator