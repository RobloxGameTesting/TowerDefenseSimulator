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
		Preload = true,
		Properties = { Looped = false }
	})

	self.Executables = {
		Death = function()
			v:Play()

			local pivot = self.Model:GetPivot()
			local children = { workspace.Terrain }

			for _, childName in { "Ground", "Cliff", "Map" } do
				local child = workspace:FindFirstChild(childName)

				if child then
					table.insert(children, child)
				end
			end

			local orbBone = self.Model:GetAttribute("OrbBone")

			if orbBone then
				local v2 = orbBone:Get()

				if not v2 then
					return
				end

				v2.Position += Vector3.new(0, -50, 0)
			end

			local raycastParams = RaycastParams.new()
			raycastParams.FilterType = Enum.RaycastFilterType.Include
			raycastParams.FilterDescendantsInstances = children

			local raycastResult = workspace:Raycast(pivot.Position, Vector3.new(0, -1000, 0), raycastParams)

			if not raycastResult then
				return
			end

			self.DisablePathRendering = true

			local tween = TweenService:Create(
				self.Model,
				TweenInfo.new(0.5, Enum.EasingStyle.Exponential, Enum.EasingDirection.In),
				{ Position = raycastResult.Position }
			)

			self.Maid:Mark(function()
				tween:Cancel()
			end)
			tween:Play()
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

			local superNovaDebuff = primaryPart:FindFirstChild("SuperNovaDebuff")

			if superNovaDebuff then
				superNovaDebuff:Destroy()
			end

			local superNovaDebuff2 = UnstableCore.Debuff:Clone()
			superNovaDebuff2.Name = "SuperNovaDebuff"
			superNovaDebuff2.CFrame = primaryPart.CFrame
			superNovaDebuff2.Parent = primaryPart
			EmitterManager.manualEmit(superNovaDebuff2)
			TimescaleUtilities.CleanUp(superNovaDebuff2, p)
		end
	}
end

return Animator