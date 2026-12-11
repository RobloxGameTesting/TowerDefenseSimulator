local Animator = {}
Animator.__index = Animator

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Spitball = ReplicatedStorage.Assets.Effects.Mob.Spitball

function Animator:Initialize()
	self.Shooting = false
	self.BeamPos = Vector3.new(0, 0, 0)

	local v = Animation.new({
		Track = self.Model.Animations.CoreIntro,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.CoreLoop,
		Target = self.Model.AnimationController
	})

	local v3 = Animation.new({
		Track = self.Model.Animations.CoreOutro,
		Target = self.Model.AnimationController
	})

	local random = Random.new()

	local beamEnd = self.Model.HumanoidRootPart:WaitForChild("BeamEnd")

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.EnabledRageEffect(enabled)
		for _, emitter in pairs(self.Model:GetDescendants()) do
			if emitter.Name == "Rage" and emitter:IsA("ParticleEmitter") then
				emitter.Enabled = enabled
			end
		end
	end

	function self.EnableBeam(enabled)
		local humanoidRootPart = self.Model.HumanoidRootPart
		local head = self.Model.Head
		local beamEnd2 = humanoidRootPart.BeamEnd

		for _, effect in pairs(beamEnd2:GetChildren()) do
			if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
				effect.Enabled = enabled
			end
		end

		if enabled then
			head.Laser:Play()
		else
			head.Laser:Stop()
		end
	end

	self.Executables = {
		Barrage = function(shooting, _, p)
			self.Shooting = shooting

			if shooting then
				v:Play()

				v.Controller.Stopped:Wait()

				v2:Play()
				self.Face(p)
				self.EnableBeam(true)
			else
				v2:Stop()
				v3:Play()
				self.EnableBeam(false)
			end
		end,
		Rage = function(_, _)
			Animation.new({
				Track = self.Model.Animations.Rage,
				Target = self.Model.AnimationController
			}):Play()
			local walkRage = self.Model.Animations.WalkRage
			local track = self.Model.AnimationController:LoadAnimation(walkRage)

			self.EnabledRageEffect(true)
			self.Model.Torso.DeathParticle.Smoke.Enabled = true

			self.WalkTrack:Stop()
			self.WalkTrack = track

			while self.WalkTrack.Length == 0 do
				self:Delay(0.001)
			end

			self:AdjustWalkSpeed()
		end,
		ScreamEffect = function(p)
			self.Model.Head.Scream:Play()
			self.Model.Head.ScreamEffect.Shockwave.Enabled = true
			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
			self:Delay(p)
			self.Model.Head.ScreamEffect.Shockwave.Enabled = false
		end,
		Scream = function()
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()

			self:Delay(0.5)
			self.Model.Head.Scream:Play()
			self.Model.Head.ScreamEffect.Shockwave.Enabled = true
			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
			self:Delay(2)
			self.Model.Head.ScreamEffect.Shockwave.Enabled = false
		end,
		Stomp = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()

			local function fn(enabled)
				for _, emitter in pairs(self.Model["Left Hand"].Effect:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = enabled
					end
				end
			end
			fn(true)

			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)

			Animation.new({
				Track = self.Model.Animations.Punch,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(1)

			self.Model.Head.Stomp:Play()
			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)

			fn(false)

			for _, emitter in pairs(self.Model.HumanoidRootPart.DebrisEffect:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount")

				if emitCount then
					emitter:Emit(emitCount)
				end
			end
		end,
		StompEffect = function(duration, p)
			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(self.Model.HumanoidRootPart.Node.WorldPosition)
			clone.Orientation = Vector3.new(90, -90, 0)

			local sound = self.Model.Head.Stomp:Clone()
			sound.Name = "Sound"
			sound.Parent = self.Model.Head
			sound.PlaybackSpeed = Random.new():NextNumber(0.9, 1.1)
			sound:Play()

			TimescaleUtilities.Delay(sound.TimeLength, function()
				sound:Destroy()
			end)

			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3, Transparency = 1 }
			):Play()

			TimescaleUtilities.Delay(duration, function()
				clone:Destroy()
			end)

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)
		end,
		PukeStart = function(p)
			local v4 = Animation.new({
				Track = self.Model.Animations.PukeIntro,
				Target = self.Model.AnimationController
			})

			local v5 = Animation.new({
				Track = self.Model.Animations.PukeLoop,
				Target = self.Model.AnimationController
			})

			local v6 = Animation.new({
				Track = self.Model.Animations.PukeOutro,
				Target = self.Model.AnimationController
			})

			self.Model.Head.Puke:Play()
			v4:Play()
			v4.Controller.Stopped:Wait()

			v5:Play()
			self:Delay(p)
			v5:Stop()
			v6:Play()
		end,
		AcidBall = function(vector3: Vector3, p: number)
			local vector3_2 = Vector3.new(vector3.X, self.Model.HumanoidRootPart.Node.WorldPosition.Y, vector3.Z)
			local clone = Spitball:Clone()
			local worldPosition = self.Model.Head.ScreamEffect.WorldPosition
			local v4 = worldPosition:Lerp(vector3_2, 0.5) + Vector3.new(0, random:NextNumber(9, 14))
			local total = 0
			clone:PivotTo(CFrame.new(worldPosition))
			clone.Transparency = 0
			clone.Parent = workspace.Trash

			clone.Bits.Enabled = true
			clone.Trail.Enabled = true

			TimescaleUtilities.Delay(p + 2, function()
				clone:Destroy()
			end)

			local heartbeatConnection = nil
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * GameState.TimeScale

				if p <= total then
					clone.Bits.Enabled = false
					clone.Trail.Enabled = false

					for _, emitter in ipairs(clone.Effect:GetChildren()) do
						if emitter:IsA("ParticleEmitter") then
							emitter:Emit(emitter:GetAttribute("EmitCount") or 1)
						end
					end

					clone.Transparency = 1
					clone.Impact.PlayOnRemove = true
					clone.Impact:Destroy()

					heartbeatConnection:Disconnect()
				else
					local v5 = math.clamp(total / p, 0, 1)

					clone:PivotTo(CFrame.new(worldPosition:Lerp(v4, v5):Lerp(v4:Lerp(vector3_2, v5), v5)))
				end
			end)
		end,
		BeamPosition = function(beamPos)
			self.BeamPos = beamPos
		end,
		Death = function()
			local v4 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v4:Play()

			self.Model.Head.Scream:Play()

			task.defer(function()
				while v4.Controller.Length == 0 do
					self:Delay(0.001)
				end

				self:Delay(v4.Controller.Length * 0.98)
				v4.Controller:AdjustSpeed(0)
			end)

			local lastTime = tick()

			self.Model.Folder.Backpack.Effect.Bolts.Enabled = false

			for _, part in pairs(self.Model:GetDescendants()) do
				if part:IsA("BasePart") and part.Material == Enum.Material.Neon then
					TweenService:Create(
						part,
						TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, 0, false, 0),
						{
							Color = Color3.new(0.0823529, 0.0823529, 0.0823529)
						}
					):Play()
				end
			end

			self.EnabledRageEffect(false)

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)

			while (tick() - lastTime) * GameState.TimeScale < 6 do
				local cframe = CFrame.new(
					Random.new():NextNumber(-4, 4),
					Random.new():NextNumber(-3, 3),
					Random.new():NextNumber(-3, 3)
				)

				local v5 = self.Model.HumanoidRootPart.CFrame * cframe

				EffectsController.Explosion({
					["Position"] = v5.Position,
					Radius = Random.new():NextNumber(1.5, 3.5),
					Color = BrickColor.new(Color3.new(1, 0.666667, 0)),
					Sound = 5264403010,
					Material = Enum.Material.Neon,
					Particles = true,
					Visible = true
				})

				self:Delay(Random.new():NextNumber(0.2, 0.4))
			end

			for _, emitter in pairs(self.Model.Torso.DeathParticle:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name ~= "Smoke" then
					emitter.Enabled = false
				end
			end
		end
	}

	function self.OnStepFunction(p)
		if self.Shooting then
			local humanoidRootPart = self.Model.HumanoidRootPart
			beamEnd.WorldCFrame = beamEnd.WorldCFrame:Lerp(CFrame.new(self.BeamPos), p * 6)
			humanoidRootPart.CFrame = humanoidRootPart.CFrame:Lerp(self.Face(self.BeamPos), p * 8)
		end
	end
end

return Animator