local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}
	self._enemeyBeams = {}
	self._currentBeams = {}
	self._shield = nil

	self.Maid:Mark(function()
		if self._shield then
			self._shield:Destroy()
		end

		for _, currentBeam in self._currentBeams do
			for _, v in currentBeam do
				v:Destroy()
			end
		end
	end)

	for _, child in self.Model.Animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true
		})
	end

	self.Executables = {
		Charge = function()
			self._animations.ShootLoop:Play()
			self._animations.Charge:Play()

			for _, child in self.Model.MuzzleFlash.Value:GetChildren() do
				child.Enabled = true
			end
		end,
		Outro = function()
			self._animations.ShootLoop:Stop()
			self._animations.Charge:Stop()
			self._animations.Outro:Play()

			for _, child in self.Model.MuzzleFlash.Value:GetChildren() do
				child.Enabled = false
			end
		end,
		HealingBeams = function(enemeyBeams)
			self._enemeyBeams = enemeyBeams
		end,
		Shield = function(p)
			if self._shield then
				self._shield:Destroy()
				self._shield = nil
			end

			if p then
				local corruptedMedicShield = ReplicatedStorage.Assets.Effects.Mob["Corrupted Medic"].Shield:Clone()
				corruptedMedicShield.CFrame = self.Model.PrimaryPart.CFrame
				corruptedMedicShield.Name = "CorruptedMedicShield"

				local weldConstraint = Instance.new("WeldConstraint")
				weldConstraint.Part0 = self.Model.PrimaryPart
				weldConstraint.Part1 = corruptedMedicShield

				weldConstraint.Parent = corruptedMedicShield
				corruptedMedicShield.Parent = workspace.Terrain
				self._shield = corruptedMedicShield
			end
		end
	}

	self:BindToStep("UpdateBeams", function()
		for k, currentBeam in self._currentBeams do
			if table.find(self._enemeyBeams, k) then
				continue
			end

			for _, v in currentBeam do
				v:Destroy()
			end

			self._currentBeams[k] = nil
		end

		for _, enemeyBeam in self._enemeyBeams do
			if self._currentBeams[enemeyBeam] or not enemeyBeam.Parent or not enemeyBeam.PrimaryPart then
				continue
			end

			local clones = {}

			for _, child in ReplicatedStorage.Assets.Effects.Mob["Corrupted Medic"].Beams:GetChildren() do
				local corruptedMedicBeamAttachment = enemeyBeam.PrimaryPart:FindFirstChild("CorruptedMedicBeamAttachment")

				if not corruptedMedicBeamAttachment then
					corruptedMedicBeamAttachment = Instance.new("Attachment")
					corruptedMedicBeamAttachment.Name = "CorruptedMedicBeamAttachment"
					corruptedMedicBeamAttachment.Parent = enemeyBeam.PrimaryPart
				end

				local clone = child:Clone()
				clone.Attachment0 = self.Model.MuzzleFlash.Value
				clone.Attachment1 = corruptedMedicBeamAttachment
				clone.Parent = workspace.Terrain
				table.insert(clones, clone)
			end

			self._currentBeams[enemeyBeam] = clones
		end
	end)
end

return Animator