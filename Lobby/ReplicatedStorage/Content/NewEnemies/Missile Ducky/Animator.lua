local Debris = game:GetService("Debris")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local CustomProjectile = require(ReplicatedStorage.Shared.Modules.CustomProjectile)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)

local CurrentCamera = workspace.CurrentCamera
local MissileDucky = ReplicatedStorage.Assets.Effects.Mob.MissileDucky

local Animator = {}
Animator.__index = Animator

local function stepProjectile(data)
	local timeToDest = data.timeToDest
	local alpha = data.alpha
	local position = data.lastCFrame.Position
	local start = data.start
	local goal = data.goal
	local cframe = CFrame.lookAt(start, goal)
	local lerped = cframe:Lerp(CFrame.lookAlong(goal, cframe.LookVector), alpha)

	local v = (goal - start).Magnitude / 2 * data.heightFactor
	local v2 = math.sin(alpha * 3.141592653589793)
	local v3 = math.min(math.sin(alpha * 3.141592653589793) * 2, 1)
	local v4 = data.elapsedTime * 10
	local v5 = math.pow(-1, data.dir)
	local v6 = lerped * CFrame.new(v5 * 1.5 * math.cos(v4) * v3, v * v2 + math.sin(v4) * 1.5 * v3, 0)
	local unit = (v6.Position - position).Unit
	return CFrame.new(v6.Position, v6.Position + unit) * CFrame.Angles(
		0,
		0,
		v5 * -12.566370614359172 * timeToDest * alpha
	)
end

local function projectileFinished(p)
	local part = p.part
	local clone = MissileDucky.RocketExplosion:Clone()
	clone.Position = p.goal + Vector3.new(0, 1, 0)
	clone.Parent = CurrentCamera
	Debris:AddItem(clone, 2)

	EmitterManager.manualEmit(clone)

	EasySound.Play({
		id = 115428290108131,
		volume = 0.5,
		destroyOnEnd = true,
		soundGroupName = "Enemies",
		parent = clone
	})

	part.Transparency = 1
	EmitterManager.toggle(part.Flame, false)
	Debris:AddItem(part, 1)
end

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")
	local start = self.Model.PrimaryPart.ROOT.DEF_CANNON.Start

	local v = Animation.new({
		Target = animationController,
		Track = animations.Fire,
		Preload = true
	})

	local v2 = EasySound.Create({
		id = 113701525344643,
		name = "Fire",
		volume = 0.5,
		soundGroupName = "Enemies",
		parent = self.Model.PrimaryPart
	})

	self.Executables = {
		Fire = function(position: Vector3, duration: number, radius: number, dir: number, heightFactor: number)
			local worldPosition = start.WorldPosition

			self:Face(position)
			v:Play()

			local clone = MissileDucky.Missile:Clone()
			clone.Parent = CurrentCamera

			clone.Position = worldPosition
			EmitterManager.manualEmit(start)

			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = "full",
				radius = radius,
				tweenInfo = TweenInfo.new(duration),
				lifeTime = duration,
				color3 = Color3.fromRGB(255, 0, 64),
				position = position,
				fadeInTime = 0.25
			})

			v2:Play()

			CustomProjectile:ThrowProjectile(
				worldPosition,
				position,
				duration,
				clone,
				stepProjectile,
				projectileFinished,
				{ dir = dir, heightFactor = heightFactor }
			)
		end,
		Death = function()
			Animation.new({ Target = animationController, Track = animations.Death }):Play()
		end
	}
end

return Animator