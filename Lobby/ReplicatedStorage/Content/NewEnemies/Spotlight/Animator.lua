local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local BoneUtil = require(ReplicatedStorage.Shared.Modules.BoneUtil)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		Animation = self.Model.Animations.Death,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	local clone = ReplicatedStorage.Assets.Effects.Mob.Spotlight.Effect:Clone()
	clone.Parent = workspace.Trash

	local clone2 = ReplicatedStorage.Assets.Effects.Mob.Spotlight.Start:Clone()
	clone2.Parent = workspace.Trash

	clone2.Start.Moonlight.Attachment1 = clone.PrimaryPart.Attachment

	self.Maid:Mark(clone)
	self.Maid:Mark(clone2)

	self:SetYHeight(8)

	local cframe = self.Model.HeadObject.Value.CFrame

	local lowerTorso = self.Model.PrimaryPart.Root.LowerTorso
	local cframe2 = lowerTorso.CFrame

	self:BindToStep("UpdateModelAndEffects", function(p)
		local pathPosition = self.Replicator:Get("PathPosition") or nil

		for _, effect in clone:GetDescendants() do
			if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
				continue
			end

			effect.Enabled = pathPosition ~= nil
		end

		for _, effect in clone2:GetDescendants() do
			if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
				continue
			end

			effect.Enabled = pathPosition ~= nil
		end

		clone:ScaleTo(self.Stats.SpotlightRadius)

		if pathPosition then
			clone.PrimaryPart.Position = pathPosition + Vector3.new(0, 0.03, 0)
			clone2.Position = self.Model.StartAttachment.Value.WorldPosition
			local faceWorldPositionLocal = BoneUtil.faceWorldPositionLocal(
				self.Model.HeadObject.Value,
				pathPosition,
				nil,
				CFrame.Angles(0, 3.141592653589793, 0)
			)

			self.Model.HeadObject.Value.CFrame = self.Model.HeadObject.Value.CFrame:Lerp(faceWorldPositionLocal, p * 2)

			local faceWorldPositionLockAxis = BoneUtil.faceWorldPositionLockAxis(
				lowerTorso,
				pathPosition,
				Vector3.new(0, 1, 0),
				CFrame.Angles(0, 3.141592653589793, 0)
			)

			lowerTorso.CFrame = lowerTorso.CFrame:Lerp(faceWorldPositionLockAxis, p * 2)
		else
			self.Model.HeadObject.Value.CFrame = self.Model.HeadObject.Value.CFrame:Lerp(cframe, p * 2)

			lowerTorso.CFrame = lowerTorso.CFrame:Lerp(cframe2, p * 2)
		end
	end)

	self.Executables = {
		Death = function()
			TweenService:Create(
				self.Model.PrimaryPart,
				TweenInfo.new(0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
				{
					Position = self.Model.PrimaryPart.Position - Vector3.new(0, 8.5, 0)
				}
			):Play()

			v:Play()
			clone:Destroy()
			clone2:Destroy()
		end
	}
end

return Animator