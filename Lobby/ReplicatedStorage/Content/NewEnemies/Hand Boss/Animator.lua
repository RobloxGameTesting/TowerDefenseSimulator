local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local HandBoss = ReplicatedStorage.Assets.Effects.Mob:WaitForChild("HandBoss")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local model = self.Model

	local particleRef = model:WaitForChild("ParticleRef")
	local humanoidRootPart = model.HumanoidRootPart
	local cframe = humanoidRootPart.CFrame

	local meshPart = model:FindFirstChildWhichIsA("MeshPart")
	local bone = meshPart:FindFirstChildWhichIsA("Bone"):FindFirstChildWhichIsA("Bone")

	local v = Animation.new({
		Track = self.Model.Animations.Summon,
		Target = self.Model.AnimationController
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Shoot,
		Target = self.Model.AnimationController
	})

	function self.FacePos(p, p2)
		local _identity = CFrame.identity
		local cframe2

		if p then
			cframe2 = CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
		else
			cframe2 = cframe - cframe.Position + humanoidRootPart.Position
		end

		TweenService:Create(
			self.Model.HumanoidRootPart,
			TweenInfo.new(
				(p2 == nil or not p2) and 0.5 or p2,
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.Out,
				0,
				false,
				0
			),
			{ CFrame = cframe2 }
		):Play()
	end

	self.Executables = {
		Shoot = function(position, _, _, _, p, p2)
			if p == 1 then
				cframe = humanoidRootPart.CFrame
			end

			v2:Play()
			self.FacePos(position, 0.65)
			self:Delay(0.73)

			for _, emitter in pairs(particleRef.MuzzleFlash.Value:GetChildren()) do
				if not emitter:IsA("ParticleEmitter") then
					continue
				end

				local emitCount = emitter:GetAttribute("EmitCount") or 1

				if emitCount then
					emitter:Emit(emitCount)
				end
			end

			local clone = HandBoss:WaitForChild("Bullet"):Clone()
			clone.Parent = workspace.CurrentCamera

			ItemDrop.Drop(
				particleRef.MuzzleFlash.Value.WorldCFrame.Position,
				position,
				clone,
				3,
				-0.9,
				3.7,
				function(_, p3, p4)
					local v3 = CFrame.lookAt(p4, p3) * CFrame.Angles(0, 1.5707963267948966, 0)
					return v3 - v3.Position
				end
			):andThen(function(_)
				clone:Destroy()
				EmitterManager.Emit("ImpactExplosion", CFrame.new(position), p2)
				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end)
		end,
		Summon = function(p)
			v:Play()

			humanoidRootPart.Sparkles.Enabled = true
			SoundService:PlayLocalSound(humanoidRootPart.Summon)

			self:Delay(p)
			v:Stop()
			humanoidRootPart.Sparkles.Enabled = false
		end,
		Slam = function(position, duration, p)
			Animation.new({
				Track = self.Model.Animations.Slam,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.6)

			local clone = ReplicatedStorage.Assets.Effects.Mob.SonicBoom:Clone()
			clone.CFrame = CFrame.new(position)
			clone.Orientation = Vector3.new(90, -90, 0)

			SoundService:PlayLocalSound(humanoidRootPart.Stomp)

			clone.Parent = workspace.CurrentCamera
			local vector3 = Vector3.new(p * duration, p * duration, 0.1)
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 0),
				{ Size = vector3 }
			):Play()
			TweenService:Create(
				clone,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ Transparency = 1 }
			):Play()
			game.Debris:AddItem(clone, duration)
			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

			EmitterManager.Emit("WindExplosion", CFrame.new(position), p * duration / 4)
		end,
		Face = function(p, p2)
			self.FacePos(p, p2)
		end,
		GoTo = function(p, duration)
			cframe = humanoidRootPart.CFrame

			local cframe2 = CFrame.new(
				humanoidRootPart.CFrame.Position,
				(Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z))
			)
			local cframe3 = (cframe2 - cframe2.Position + p) * CFrame.new(0, 4, 2.5)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = cframe3 }
			):Play()
		end,
		Stun = function(p)
			local v3 = Animation.new({
				Track = self.Model.Animations.Stun,
				Target = self.Model.AnimationController
			})

			for _, emitter in pairs(meshPart:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name == "BurnEffect" then
					emitter.Enabled = true
				end
			end

			EmitterManager.Emit("ImpactExplosion", humanoidRootPart.CFrame)

			v3:Play()
			self:Delay(p)
			v3:Stop()

			for _, emitter in pairs(meshPart:GetChildren()) do
				if emitter:IsA("ParticleEmitter") and emitter.Name == "BurnEffect" then
					emitter.Enabled = false
				end
			end

			Animation.new({
				Track = self.Model.Animations.StunEnd,
				Target = self.Model.AnimationController
			}):Play()
		end,
		Rush = function()
			self.PathDistance = 0
			self.PathName = "BossPath"
			self:RefreshPath()
		end,
		Kill = function(instance)
			Animation.new({
				Track = self.Model.Animations.Kill,
				Target = self.Model.AnimationController
			}):Play()
			self:Delay(0.5)
			local steppedConnection = nil
			local v3 = bone.TransformedWorldCFrame
			steppedConnection = RunService.Stepped:Connect(function(_)
				if instance and instance.Parent then
					instance:PivotTo(bone.TransformedWorldCFrame * (CFrame.new(0, 0, 1) * CFrame.Angles(1.5707963267948966, 0, 0)))

					if instance.PrimaryPart then
						v3 = instance.PrimaryPart.CFrame
					end
				else
					EmitterManager.Emit("HandKill", v3, nil, nil, nil, nil, {
						priority = "GameplayCritical"
					})

					steppedConnection:Disconnect()
				end
			end)
		end,
		Return = function(duration)
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0),
				{ CFrame = cframe }
			):Play()
		end,
		Death = function()
			local v3 = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v3:Play()

			Shaker:Shake({ 2, 5, 0.25, 0.5 }, 1.25, 0.5)

			local controller = v3.Controller
			local v4 = false
			local cframe2 = humanoidRootPart.CFrame
			controller:GetMarkerReachedSignal("Shrink"):Connect(function()
				local total = 0

				EmitterManager.Emit("HandKill", cframe2, 2, nil, nil, nil, {
					priority = "GameplayCritical"
				})

				local heartbeatConnection = nil
				heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
					total += dt

					local v5 = total / 1
					model:ScaleTo((math.clamp(1 - v5, 0.0001, 1)))

					if total >= 1 then
						heartbeatConnection:Disconnect()
						v4 = true
					end
				end)
			end)

			while not v4 do
				self:Delay(0)
			end

			EmitterManager.Emit("HandDie", cframe2, 2, nil, nil, nil, {
				priority = "GameplayCritical"
			})
		end
	}
end

return Animator