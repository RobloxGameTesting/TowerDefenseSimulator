local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

local v = {
	Graveyard = function(p): string
		if p > 0 then
			return "GraveyardExplosion2"
		end

		return "GraveyardExplosion"
	end,
	["Frost Legion"] = function(_): string
		return "FrostExplosion"
	end
}

function Animator:Initialize()
	local animations = self.Model:FindFirstChild("Animations")

	self.animController = self.Model:FindFirstChild("AnimationController")

	self._walkAnim = Animation.new({ Track = animations.Walk, Target = self.animController })

	self._idleAnim = Animation.new({
		Track = animations.Idle,
		Target = self.animController,
		IgnorePriority = true
	})

	self._idleTrack = nil
	self._fireAnim = Animation.new({ Track = animations.Fire, Target = self.animController })

	self._firing = false
	self._lastShot = tick()
	self._soundPools = {}

	self.Executables = {
		ShootState = function(flag: boolean)
			if flag then
				self:_doIdle()
			else
				self:_doWalk()
			end
		end,
		Death = function()
			self.Dead = true
			Animation.new({ Track = animations.Death, Target = self.animController }):Play()

			self._walkAnim:Stop()
			self._idleAnim:Stop()

			self.Model.HumanoidRootPart.Death:Play()
		end,
		Face = function(vector3: Vector3)
			self:Face(vector3, TweenInfo.new(0.3))
		end,
		Shoot = function(vector3: Vector3)
			self:fire(vector3)
		end,
		Projectile = function(state)
			local handle = self.Model.Weapon:FindFirstChild("Gun"):FindFirstChild("Handle")

			if not handle then
				return
			end

			local clone = self:GetProjectileModel():Clone()
			clone.Anchored = true
			clone.Parent = workspace.CurrentCamera

			if not clone:GetAttribute("Transparent") then
				clone.Transparency = 0
			end

			for _, descendant in clone:GetDescendants() do
				if descendant:IsA("Weld") or descendant:IsA("WeldConstraint") then
					descendant:Destroy()
				elseif descendant:IsA("Beam") or descendant:IsA("Trail") or descendant:IsA("ParticleEmitter") then
					descendant.Enabled = true
				end
			end

			local start = handle:FindFirstChild("Start")
			state.start = start and start.WorldPosition or handle.Position

			EmitterManager.manualEmit(start)

			self._fireAnim:Play()
			self:fire()

			ItemDrop.Drop(
				state.start,
				state.goal,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(_, p, p2)
					local cframe = CFrame.lookAt(p2, p)

					return cframe - cframe.Position
				end
			):andThen(function(_)
				clone:Destroy()

				if v[self.Model.Name] then
					EmitterManager.Emit(v[self.Model.Name](self.Upgrade), CFrame.new(state.goal), state.radius)
				else
					EffectsController.Explosion({ Position = state.goal, Radius = state.radius })
				end
			end)
		end
	}

	local airdropData = self.Replicator.State.airdropData

	if airdropData then
		self:spawnAnimation(airdropData)
	else
		self:_doWalk()
	end

	self.Maid:Mark(function()
		if self._soundPools then
			for _, soundPool in self._soundPools do
				soundPool:destroy()
			end

			self._soundPools = nil
		end
	end)
end

function Animator:spawnAnimation(data)
	local landTime = data.landTime
	local path = self.Path
	local scalar = path:GetScalar(self.PathDistance)
	local scalar2 = path:GetScalar(self.PathDistance - 0.1)
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")
	local v2

	if self.Model.Name == "Frost Legion" then
		v2 = false
	else
		v2 = self.Model:FindFirstChild("Parachute")
	end

	local v3 = -humanoidRootPart.HeightOffset.Position

	local v4 = CFrame.lookAt(scalar, scalar2) * CFrame.new(v3)
	local position = v4.Position
	local cframe = CFrame.lookAt(data.dropPosition, (Vector3.new(position.X, data.dropPosition.Y, position.Z)))

	self.Model:PivotTo(cframe)

	local v5 = Animation.new({
		Track = self.Model:WaitForChild("Animations"):WaitForChild("Parachute"),
		Target = self.animController
	}):Play()

	if v2 then
		v2.Transparency = 0
		v2.Deploy:Play()
	end

	local magnitude = (cframe.Position - v4.Position).Magnitude
	local function updateTween(p)
		local lerped = cframe:Lerp(v4, p)
		local v6 = math.acos((lerped.LookVector:Dot(v4.LookVector))) * 0.5
		local v7 = v6 ~= v6 and 0 or v6
		self.Model:PivotTo(lerped * CFrame.Angles(0, 0, v7) * CFrame.Angles(math.rad(magnitude * (1 - p) * 0.5), 0, 0))
	end

	local function onFinished()
		if v2 then
			v2.Transparency = 1
			v2.Land:Play()
		end

		v5:Stop()
	end

	local v6 = workspace:GetServerTimeNow() - data.spawnTime
	local tweenInfo = TweenInfo.new(landTime - v6, Enum.EasingStyle.Quad)
	NewTween(self.Model, tweenInfo, updateTween, onFinished)
end

function Animator:_doWalk()
	self._idleAnim:Stop()
	self._walkAnim:Play()
	local v2 = self.Speed / 3.5
	self._walkAnim:AdjustSpeed(v2)
end

function Animator:_doIdle()
	self._walkAnim:Stop()

	if self._idleTrack == nil or not self._idleTrack.IsPlaying then
		self._idleTrack = self._idleAnim:Play()
	end
end

function Animator:fire()
	local handle = self.Model.Weapon.Gun.Handle
	local start = handle.Start
	local fire = handle.Fire

	if fire and fire:IsA("Sound") then
		self._soundPools = self._soundPools or {}
		local v2 = self._soundPools[fire]

		if not v2 then
			local v3 = string.match(fire.SoundId or "", "%d+")
			local id = v3 and tonumber(v3)

			if id then
				v2 = SoundPool.new({
					id = id,
					parent = fire.Parent,
					volume = fire.Volume,
					size = 5,
					audioGroup = "Towers",
					timeScaled = true
				})

				self._soundPools[fire] = v2
			end
		end

		if v2 then
			local playbackSpeed = fire:GetAttribute("PlaybackSpeed") or fire.PlaybackSpeed or 1

			v2:play({
				playbackSpeed = random:NextNumber(playbackSpeed * 0.9, playbackSpeed * 1.2) * GameState.TimeScale,
				volume = fire.Volume
			})
		else
			fire.PlaybackSpeed = random:NextNumber(0.8, 1.2) * GameState.TimeScale
			fire:Play()
		end
	end

	self._fireAnim:Play()
	EmitterManager.manualEmit(start)
end

function Animator:GetProjectileModel()
	return self.Model.Weapon:FindFirstChild("Gun"):WaitForChild("Shell")
end

return Animator