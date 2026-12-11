local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
require(ReplicatedStorage.Shared.Modules.spr)

local PlsDonate = ReplicatedStorage.Assets.Effects.Mob.PlsDonate

local Animator = {}

Animator.__index = Animator

function Animator:_playAnimation(p: string)
	self._animations[p]:Play()
end

function Animator:_cameraShake(p: number)
	Shaker:Shake({ p, 10, 0.1, 1 }, 0.2, 0.5)
end

function Animator:_toggleDragEffect(enabled: boolean)
	for _, child in self.Model.Handle.Attachment:GetChildren() do
		child.Enabled = enabled
	end
end

function Animator:_bright()
	TweenService:Create(game.Lighting, TweenInfo.new(0.1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		ExposureCompensation = 1.25
	}):Play()

	TimescaleUtilities.Delay(0.1, function()
		TweenService:Create(game.Lighting, TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
			ExposureCompensation = 0
		}):Play()
	end)
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")

	self._animations = {
		eurekaRain = Animation.new({
			Track = self.Model.Animations.Rain,
			Target = animationController,
			Preload = true
		}),
		death = Animation.new({
			Track = self.Model.Animations.Death,
			Target = animationController,
			Preload = true
		}),
		hammerSlam = Animation.new({
			Track = self.Model.Animations.HammerSlam,
			Target = animationController,
			Preload = true
		}),
		catSummon = Animation.new({
			Track = self.Model.Animations.CatSummon,
			Target = animationController,
			Preload = true
		})
	}

	self.Executables = {
		Death = function()
			self:_playAnimation("death")
			self.Model.HumanoidRootPart.Death:Play()
		end,
		hammerSlam = function()
			self:_toggleDragEffect(false)
			self.Model.HumanoidRootPart.HammerStun:Play()
			self:_playAnimation("hammerSlam")
			self:Delay(1.5)

			self.Model.Handle.Effect.PointLight.Brightness = 15
			TweenService:Create(
				self.Model.Handle.Effect.PointLight,
				TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()

			self:_cameraShake(4)
			local clone = PlsDonate.HammerSlam:Clone()
			clone.Parent = workspace

			self:_bright()
			clone.CFrame = self.Model.HumanoidRootPart.CFrame * CFrame.new(-1, -3, -6.7)
			EmitterManager.manualEmit(clone.Attachment)

			self:Delay(1)
			self:_toggleDragEffect(true)
		end,
		catSummon = function()
			self:_playAnimation("catSummon")
			self.Model.HumanoidRootPart.CatSummon:Play()
			self:Delay(2)
		end,
		playRain = function()
			self:_toggleDragEffect(false)
			self.Model.HumanoidRootPart.RobuxSummon:Play()

			self:_playAnimation("eurekaRain")
			self:Delay(1)

			self.Model.Handle.Effect.PointLight.Brightness = 15
			TweenService:Create(
				self.Model.Handle.Effect.PointLight,
				TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ Brightness = 0 }
			):Play()

			EmitterManager.manualEmit(self.Model.Handle.Effect)
			self:_cameraShake(2)
			self:Delay(1)
			self:_toggleDragEffect(true)
		end,
		rainVisalize = function(data)
			local clone = PlsDonate.Coin:Clone()
			clone.Position = data.startPosition
			clone.Parent = workspace.Trash
			clone.Spawn:Play()

			ItemDrop.Drop(
				data.startPosition,
				data.endPosition,
				clone,
				data.dt,
				data.gravity,
				data.velocity,
				function(p, p2, p3)
					return (CFrame.lookAt(p3, p2) * CFrame.Angles(0, math.rad(p) * 80, -math.rad(p) * 20)).Rotation
				end
			):andThen(function()
				clone.Impact:Play()
				local clone2 = PlsDonate.CoinImpact:Clone()
				clone2.Position = data.endPosition
				clone2.Parent = workspace.Trash
				EmitterManager.manualEmit(clone2)

				clone["1"].PointLight.Brightness = 12
				TweenService:Create(
					clone["1"].PointLight,
					TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ Brightness = 0 }
				):Play()

				clone.Transparency = 1

				for _, effect in clone:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
						effect.Enabled = false
					end
				end

				TimescaleUtilities.CleanUp(clone, 3)
				TimescaleUtilities.CleanUp(clone2, 3)
			end)
		end
	}
end

return Animator