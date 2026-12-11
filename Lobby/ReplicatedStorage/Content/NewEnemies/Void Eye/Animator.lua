local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local v = self.Path:GetScalar(self.PathDistance + 0.1)
	local v2 = SpringClass.new(0, 0.5, 9.5)
	local v3 = SpringClass.new(0, 0.2, 7)

	local v4 = v

	local numberValue = Instance.new("NumberValue")
	numberValue.Value = 1206
	local scale = self.Model:GetScale()
	self.Model:ScaleTo(0.01)

	local v5 = { value = 0.01 }

	spr.target(v5, 0.3, 0.7, { value = scale })

	TweenService:Create(numberValue, TweenInfo.new(4.25, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
		Value = 0
	}):Play()

	self.Maid:Mark(RunService.RenderStepped:Connect(function(dt)
		self.Model:ScaleTo(v5.value)

		local v6 = math.sin(os.clock() * 3.25) * 0.3
		local v7 = math.sin(os.clock() * 4.25) * 0
		local v8 = math.sin(os.clock() * 2.25) * 0.3

		v4 = v4:Lerp(v, dt * 4)

		local cframe = CFrame.new(self.Position, v4) * CFrame.new(0, 4, v2.p) * CFrame.new(
			0,
			math.sin(os.clock() * 4.25) * 0.15,
			math.sin(os.clock() * 3.25) * 0.3
		) * CFrame.Angles(math.rad(math.cos(os.clock() * 3.3) * 10), 0, 0) * CFrame.Angles(math.rad(v3.p * 20), 0, 0) * CFrame.Angles(math.rad(numberValue.Value), 0, 0) + Vector3.new(v6, v7, v8)

		self.Model.Eye.CFrame = cframe
	end))

	self.Executables = {
		Face = function(p)
			v = p
		end,
		Fire = function(position)
			TweenService:Create(self.Model.Eye.SurfaceAppearance, TweenInfo.new(0.02), {
				EmissiveStrength = 120
			}):Play()
			TimescaleUtilities.Delay(0.02, function()
				if not self:IsAlive() then
					return
				end

				TweenService:Create(
					self.Model.Eye.SurfaceAppearance,
					TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
					{ EmissiveStrength = 3.5 }
				):Play()
			end)

			v2.v += 50
			v3.v += 50

			local clone = ReplicatedStorage.Assets.Effects.Mob.VoidReaver.EyeExplosion:Clone()

			local clone2 = ReplicatedStorage.Assets.Effects.Mob.VoidReaver.Projectile:Clone()
			clone2.Parent = workspace.Trash

			clone2.CFrame = CFrame.new(self.Model.Eye.Position, position)

			ItemDrop.Drop(
				self.Model.Eye.Position,
				position,
				clone2,
				self.Stats.ProjectileData.dtMultiplier,
				self.Stats.ProjectileData.gravity,
				self.Stats.ProjectileData.velocity,
				function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			):andThen(function()
				for _, effect in clone2:GetDescendants() do
					if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
						effect.Enabled = false
					end
				end

				TimescaleUtilities.CleanUp(clone2, 3)

				clone:ScaleTo(self.Stats.ExplosionRadius)
				clone:PivotTo(CFrame.new(position))
				clone.Parent = workspace
				EmitterManager.manualEmit(clone)
				TimescaleUtilities.CleanUp(clone, 3)
			end)
		end,
		Death = function()
			warn("should play death anim")
		end
	}

	self.Maid:Mark(numberValue)
end

return Animator