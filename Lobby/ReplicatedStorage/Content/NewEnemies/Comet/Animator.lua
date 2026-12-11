local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Trail = ReplicatedStorage.Assets.Effects.Mob.Comet.Trail

local Animator = {}
Animator.__index = Animator

function Animator.Initialize(instance)
	local trailData = instance.Stats.TrailData

	local clone = Trail:Clone()
	clone.CFrame = instance.PrimaryPart.Node.WorldCFrame * CFrame.new(0, clone.Size.Y / 2, 0)
	clone.Anchored = false
	clone.Massless = true

	local weldConstraint = Instance.new("WeldConstraint")
	weldConstraint.Part0 = clone
	weldConstraint.Part1 = instance.PrimaryPart
	weldConstraint.Parent = clone

	clone.Parent = workspace.Trash
	instance.Maid:Mark(clone)

	local descendants = clone:QueryDescendants("Trail")
	local v = {}

	for _, v2 in clone:QueryDescendants("ParticleEmitter") do
		v[v2] = { lifetime = v2.Lifetime, rate = v2.Rate }
	end

	local function updateLifetime(timeScale: number)
		local v2 = not instance.TimeScaled and 1 or math.max(timeScale, 0.01)

		for _, descendant in descendants do
			descendant.Lifetime = trailData.Lifetime / v2
		end

		for k, v3 in v do
			k.Lifetime = NumberRange.new(v3.lifetime.Min / v2, v3.lifetime.Max / v2)

			k.Rate = v3.rate * v2
		end
	end

	updateLifetime(GameState.TimeScale)
	instance.Maid:Mark(GameState.Replicator:GetStateChangedSignal("TimeScale"):Connect(updateLifetime))

	instance.Maid:Mark(instance.OnDestroy:Connect(function()
		instance.Maid:Unmark(clone)
		clone.Anchored = true
		weldConstraint:Destroy()

		for _, instance2 in descendants do
			instance2.Enabled = false
			TweenService:Create(instance2, TweenInfo.new(0.75), {
				Brightness = 0,
				LightEmission = 1,
				LightInfluence = 0
			}):Play()
		end

		local max = 0

		for instance2 in v do
			max = math.max(max, instance2.Lifetime.Max)
			TweenService:Create(instance2, TweenInfo.new(1), { Rate = 0 }):Play()
		end

		TransientVFX.track(clone, {
			ttl = math.max(0.75, max + 1),
			registerLOD = false
		})
	end))
end

return Animator