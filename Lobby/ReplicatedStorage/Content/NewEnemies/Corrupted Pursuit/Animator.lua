local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local CorruptedPursuit = ReplicatedStorage.Assets.Effects.Mob.CorruptedPursuit

local function stepProjectile(data)
	local alpha = data.alpha
	local start = data.start
	local goal = data.goal
	local cframe = CFrame.lookAt(start, goal)
	return (cframe:Lerp(CFrame.lookAlong(goal, cframe.LookVector), alpha))
end

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	self._animations = {}
	self._targetModels = {}

	local start = self.Model.MissleL.Start
	local start2 = self.Model.MissleR.Start

	self.Maid:Mark(function()
		self:_clearTargetModels()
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

	self.Model.PrimaryPart.Local_Root.Position += Vector3.new(0, 3, 0)

	self.Executables = {
		HighlightPoints = function(items)
			for _, item in items do
				local clone = CorruptedPursuit.CorruptedPursuit_Crosshair:Clone()
				clone.Position = item
				clone.Parent = workspace.CurrentCamera
				table.insert(self._targetModels, clone)
				EmitterManager.manualEmit(clone)
			end

			self:Delay(self.Stats.HighlightTargetDuration)
			self:_clearTargetModels()
		end,
		Attack = function(_: Vector3, items)
			if not self.Model then
				return
			end

			local timeBetweenFire = self.Stats.TimeBetweenFire
			local timeToFire = self.Stats.TimeToFire

			local count = 0
			local clone = CorruptedPursuit.RocketExplosion:Clone()
			clone.Parent = workspace.CurrentCamera

			local function fireRocket(item)
				local clone2 = CorruptedPursuit.Missile:Clone()
				clone2.Parent = workspace.CurrentCamera

				local v = if count % 2 == 0 then start else start2
				local worldPosition = v.WorldPosition

				clone2.Position = worldPosition
				EmitterManager.manualEmit(v)

				count += 1

				CustomProjectile:ThrowProjectile(
					worldPosition,
					item.position,
					item.timeToDest,
					clone2,
					stepProjectile,
					function()
						for _, effect in clone2:GetDescendants() do
							if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
								effect.Enabled = false
							end
						end

						EffectsController.Explosion({
							["Position"] = item.position,
							Radius = item.explosionSize,
							Sound = 4725504496
						})

						clone2:Destroy()
					end
				)
			end

			local v = 1 / (timeBetweenFire * 2 / self._animations.Shoot.Controller.Length)
			self._animations.Shoot:Play()
			self._animations.Shoot:AdjustSpeed(v)

			for _, item in items do
				self:Face(item.position, TweenInfo.new(TimescaleUtilities.GetScaledTime(timeToFire + timeBetweenFire)))

				TimescaleUtilities.Wait(timeToFire)

				if not self.Model.Parent then
					return
				end

				fireRocket(item)

				TimescaleUtilities.Wait(timeBetweenFire)

				if not self.Model.Parent then
					return
				end
			end

			self._animations.Shoot:Stop()

			Debris:AddItem(clone, 3)
		end,
		Death = function()
			local clone = self.Model.PrimaryPart:Clone()
			clone:GetPropertyChangedSignal("CFrame"):Connect(function()
				self.Model:PivotTo(clone.CFrame)
			end)
			local scaledTime = TimescaleUtilities.GetScaledTime(1)

			local position = self.Model.PrimaryPart.Local_Root.WorldPosition - Vector3.new(0, 10, 0)
			local tween = TweenService:Create(clone, TweenInfo.new(scaledTime), {
				Position = position
			})

			local tween2 = TweenService:Create(
				clone,
				TweenInfo.new(scaledTime / 4, Enum.EasingStyle.Circular, Enum.EasingDirection.InOut, 4),
				{
					CFrame = clone.CFrame * CFrame.Angles(0, 3.141592653589793, 0)
				}
			)

			tween:Play()
			tween2:Play()
			self:Wait(0.45)
			EffectsController.Explosion({ ["Position"] = position, Radius = 6, Sound = 4725504496 })

			clone:Destroy()
		end
	}
end

function Animator:_clearTargetModels()
	for _, targetModel in self._targetModels do
		targetModel:Destroy()
	end

	self._targetModels = {}
end

return Animator