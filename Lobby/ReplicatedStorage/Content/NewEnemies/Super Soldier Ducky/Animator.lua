local Debris = game:GetService("Debris")
game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local CurrentCamera = workspace.CurrentCamera
local SuperSoldierDucky = ReplicatedStorage.Assets.Effects.Mob.SuperSoldierDucky

local Animator = {}
Animator.__index = Animator

local function stepProjectile(data)
	local alpha = data.alpha
	return CFrame.new(data.start:Lerp(data.goal, alpha))
end

local function projectileFinished(p)
	local part = p.part
	local clone = SuperSoldierDucky.Hit:Clone()
	clone.Position = p.goal
	clone.Transparency = 1
	clone.Parent = CurrentCamera
	Debris:AddItem(clone, 2)
	EmitterManager.manualEmit(clone)

	part.Transparency = 1
	Debris:AddItem(part, 1)
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")
	local start = self.Model.PrimaryPart.ROOT.DEF_GUN.DEF_GUN_BARREL.Start

	local v = Animation.new({
		Target = animationController,
		Track = animations.Fire,
		Preload = true
	})

	local v2 = EasySound.Create({
		id = 121450057177421,
		name = "Fire",
		volume = 0.5,
		destroyOnEnd = true,
		soundGroupName = "Enemies",
		parent = self.Model.PrimaryPart
	})

	self.Executables = {
		Fire = function(vector3: Vector3, p: number)
			local worldPosition = start.WorldPosition
			self:Face(vector3)
			v:Play()

			local clone = SuperSoldierDucky.Projectile:Clone()
			clone.Position = worldPosition
			clone.Parent = workspace

			EmitterManager.manualEmit(start)
			v2:Play()
			CustomProjectile:ThrowProjectile(worldPosition, vector3, p, clone, stepProjectile, projectileFinished)
		end,
		Death = function()
			Animation.new({ Target = animationController, Track = animations.Death }):Play()
		end
	}
end

return Animator