local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local UnstableCore = ReplicatedStorage.Assets.Effects.Mob.UnstableCore

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController.Animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	self.Executables = {
		Death = function()
			v:Play()
		end,
		Explode = function(position: Vector3, p: number)
			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

			local clone = UnstableCore.Explosion:Clone()
			EmitterUtil:scaleEmitter(clone, p * 2 / clone.Size.Y)
			clone.Anchored = true
			clone.CanCollide = false
			clone.Size = Vector3.new(clone.Size.X, p * 2, p * 2)
			clone.CFrame = CFrame.new(position) * clone.CFrame.Rotation
			clone.Parent = workspace.Trash
			EmitterManager.manualEmit(clone)

			TweenService:Create(clone.SurfaceGui.CanvasGroup, TweenInfo.new(0.6), {
				GroupTransparency = 1
			}):Play()
			TimescaleUtilities.CleanUp(clone, 3)
		end,
		Debuff = function(instance, p: number)
			local primaryPart = instance and instance.PrimaryPart

			if not primaryPart then
				return
			end

			local unstableCoreDebuff = primaryPart:FindFirstChild("UnstableCoreDebuff")

			if unstableCoreDebuff then
				unstableCoreDebuff:Destroy()
			end

			local unstableCoreDebuff2 = UnstableCore.Debuff:Clone()
			unstableCoreDebuff2.Name = "UnstableCoreDebuff"
			unstableCoreDebuff2.CFrame = primaryPart.CFrame
			unstableCoreDebuff2.Parent = primaryPart
			EmitterManager.manualEmit(unstableCoreDebuff2)
			TimescaleUtilities.CleanUp(unstableCoreDebuff2, p)
		end
	}
end

return Animator