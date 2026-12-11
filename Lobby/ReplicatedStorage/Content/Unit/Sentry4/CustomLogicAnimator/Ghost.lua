local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Ghost = {}
Ghost.__index = Ghost

local random = Random.new()

function Ghost:_bulletEffect(p, position)
	local clone = self.Model.PrimaryPart.Bullet:Clone()
	clone.Parent = workspace.Trash
	clone.CFrame = CFrame.new(p, position)

	local v = (p - position).Magnitude * 0.01

	local v2 = EasySound.Create({
		id = 124258924980357,
		volume = 0.5,
		soundGroupName = "Towers",
		parent = self.Model.PrimaryPart
	})

	v2:Play()
	TimescaleUtilities.CleanUp(v2, 2)

	self.NPC.Maid:Mark(clone)

	TweenService:Create(clone.Front, TweenInfo.new(v, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
		WorldPosition = position
	}):Play()

	for _, effect in clone:GetDescendants() do
		if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
			continue
		end

		effect.Enabled = true
	end

	TimescaleUtilities.Delay(v * 0.5, function()
		local clone2 = self.Model.PrimaryPart.Hit:Clone()
		clone2.Parent = workspace.Trash
		clone2.CFrame = CFrame.new(position)
		EmitterManager.manualEmit(clone2)
		TimescaleUtilities.CleanUp(clone2, 2)

		TweenService:Create(clone.Back, TweenInfo.new(v, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
			WorldPosition = position
		}):Play()

		TimescaleUtilities.CleanUp(clone, v)
	end)
end

function Ghost.Initialize(_, npc)
	local class = {}
	setmetatable(class, Ghost)

	class.NPC = npc
	class.Model = npc.Model
	class.Model.PrimaryPart.Build:Play()

	class._animations = {}

	Animation.new({
		Track = class.Model.Animations.Idle,
		Target = class.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
		IgnorePriority = true,
		IsPersistent = true
	}):Play(0)

	for _, child in class.Model.Animations.Shoot:GetChildren() do
		class._animations[child.Name] = Animation.new({
			Track = child,
			Target = class.Model:WaitForChild("AnimationController"):WaitForChild("Animator"),
			IgnorePriority = true,
			IsPersistent = true
		})
	end

	class._armShooting = 0

	class.NPC:Thread(function()
		local target = class.NPC:FindTarget()

		if target then
			class._armShooting += 1

			if class._armShooting > 2 then
				class._armShooting = 1
			end

			local v = class._armShooting == 1 and "Left" or "Right"

			class._animations[v]:Play(0)
			EmitterManager.manualEmit(class.Model[v].Value)

			class:_bulletEffect(class.Model[v].Value.WorldPosition, target.PrimaryPart.Position)

			class.NPC:Face(target.PrimaryPart.Position)
			class.NPC:Delay(class.NPC.Cooldown)
		end
	end)

	local scale = class.Model:WaitForChild("Shield"):WaitForChild("Mesh").Scale

	local mesh_2 = class.Model:WaitForChild("Shield"):WaitForChild("Mesh")
	mesh_2.Scale = Vector3.new(0, 0, 0)
	local decal_2 = class.Model:WaitForChild("Shield"):WaitForChild("Decal")
	decal_2.Transparency = 1

	class.NPC.Executables = {
		Projectile = function(instance, _, _)
			local primaryPart = instance.PrimaryPart

			if not primaryPart then
				return
			end

			local position = primaryPart.Position

			local midpoint = (class.Model.PrimaryPart.Position + position) / 2

			local v = {
				class.Model.PrimaryPart.Position,
				class.Model.PrimaryPart.Position + Vector3.new(0, 5, 0),
				midpoint + Vector3.new(random:NextNumber(-5, 5), 5, random:NextNumber(-5, 5)),
				position + Vector3.new(0, 0, 0)
			}

			local v2 = Bezier.new(unpack(v))

			local clone = ReplicatedStorage.Assets.GhostExplosionBall:Clone()
			clone.CFrame = CFrame.new(primaryPart.Position + Vector3.new(0, 6, 0))

			clone.Parent = workspace.Trash

			class.Model.PrimaryPart.Rocket:Play()
			class.Model.PrimaryPart.Rocket.PlaybackSpeed = random:NextNumber(0.9, 1.1)

			local heartbeatConnection = nil
			local total = 0
			heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
				total += dt * 2 * GameState.TimeScale

				if total >= 1 then
					heartbeatConnection:Disconnect()
					local clone2 = ReplicatedStorage.Assets.GhostExplosion:Clone()
					clone2.CFrame = CFrame.new(primaryPart.Position)
					clone2.Parent = workspace.Trash
					EmitterManager.manualEmit(clone2)
					TimescaleUtilities.CleanUp(clone2, 2)

					clone.Transparency = 1

					for _, effect in clone:GetDescendants() do
						if not (effect:IsA("ParticleEmitter") or effect:IsA("Trail") or effect:IsA("Beam")) then
							continue
						end

						effect.Enabled = false
					end

					TimescaleUtilities.CleanUp(clone, 2)
				else
					local v3 = v2:Get((math.clamp(total, 0, 1)))
					clone.CFrame = CFrame.new(v3, position)
				end
			end)
		end,
		Shield = function(p)
			local shield = class.Model:WaitForChild("Shield")
			local mesh = shield:WaitForChild("Mesh")
			local decal = shield:WaitForChild("Decal")
			local effect = shield:WaitForChild("Effect")
			local scale2 = p and scale or Vector3.new(0, 0, 0)

			if not p then
				shield.Pop:Play()

				for _, emitter in pairs(effect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end
			end

			TweenService:Create(
				mesh,
				TweenInfo.new(1.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0),
				{ Scale = scale2 }
			):Play()

			TweenService:Create(
				decal,
				TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{
					Transparency = p and 0.8 or 1
				}
			):Play()
		end
	}
end

return Ghost