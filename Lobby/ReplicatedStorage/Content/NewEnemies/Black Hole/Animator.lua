local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local EmitterUtil = require(ReplicatedStorage.Shared.Modules.EmitterUtil)
local TransientVFX = require(ReplicatedStorage.Client.Modules.TransientVFX)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local BlackHole = ReplicatedStorage.Assets.Effects.Mob.BlackHole

local Animator = {}
Animator.__index = Animator

local function playExplosion(position: Vector3, p: number)
	local clone = BlackHole.Explosion:Clone()
	EmitterUtil:scaleEmitter(clone, p * 2 / clone.Size.X)
	clone.Size = Vector3.new(p * 2, clone.Size.Y, p * 2)
	clone.CFrame = CFrame.new(position) * clone.CFrame.Rotation
	clone.Parent = workspace.Trash
	EmitterManager.manualEmit(clone)

	TweenService:Create(clone.SurfaceGui.CanvasGroup, TweenInfo.new(0.6), { GroupTransparency = 1 }):Play()
	TransientVFX.track(clone, { ttl = 4.5 })
end

function Animator:Initialize()
	local v = Animation.new({
		Track = self.Model.Animations.Attack,
		Target = self.Model.AnimationController,
		Preload = true
	})

	local v2 = Animation.new({
		Track = self.Model.Animations.Summon,
		Target = self.Model.AnimationController,
		Properties = { Looped = false },
		Preload = true
	})

	local v3 = Animation.new({
		Track = self.Model.Animations.Death,
		Target = self.Model.AnimationController,
		Entity = self,
		Properties = { Looped = false },
		Preload = true
	})

	local weapon = self.Model.RootPart:FindFirstChild("Weapon", true)
	local cframe = self.Model:FindFirstChild("LanternVFX", true).CFrame

	local function getLanternCFrame() -- 1 equivalent call inferred from this helper
		return weapon.TransformedWorldCFrame * cframe
	end

	self.Executables = {
		Fire = function(position: Vector3, p: number, p2: number, radius: number)
			self:Face(position, TweenInfo.new(0.2))
			v:Play()

			self:CreateAreaIndicator({
				angle = 360,
				radius = radius,
				openTime = p + p2,
				cframe = CFrame.new(position)
			})

			self:Delay(p, function()
				if not self:IsAlive() then
					return
				end

				local position2 = getLanternCFrame().Position -- inferred equivalent call
				local clone = BlackHole.Projectile:Clone()
				clone:PivotTo(CFrame.lookAt(position2, position))
				clone.Parent = workspace.Trash
				TransientVFX.track(clone)
				EmitterManager.manualEmit(clone)

				CustomProjectile:ThrowProjectile(position2, position, p2, clone.PrimaryPart, function(data)
					return CFrame.lookAt(data.start:Lerp(data.goal, data.alpha), data.goal)
				end, function()
					clone.PrimaryPart.Transparency = 1
					EmitterManager.toggle(clone, false)
					TransientVFX.track(clone, { ttl = 2 })

					playExplosion(position, radius)
				end)
			end)
		end,
		Summon = function()
			v2:Play()
		end,
		Death = function()
			v3:Play()
		end
	}
end

return Animator