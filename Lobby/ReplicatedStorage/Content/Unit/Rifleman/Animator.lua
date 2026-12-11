local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)

local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")

	self.animController = self.Model:WaitForChild("AnimationController")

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
		ShootState = function(p)
			if p then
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
			self._fireAnim:Stop()

			self.Model.HumanoidRootPart.Death:Play()
		end,
		Face = function(p)
			self:Face(p, TweenInfo.new(0.3))
		end,
		Shoot = function(p)
			self:_fire(p)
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
	local parent

	if self.Model.Name == "Frost Legion" then
		parent = false
	else
		parent = self.Model:FindFirstChild("Parachute")
	end

	local v = -humanoidRootPart.HeightOffset.Position

	local v2 = CFrame.lookAt(scalar, scalar2) * CFrame.new(v)
	local position = v2.Position
	local cframe = CFrame.lookAt(data.dropPosition, (Vector3.new(position.X, data.dropPosition.Y, position.Z)))

	self.Model:PivotTo(cframe)

	local v3 = Animation.new({
		Track = self.Model:WaitForChild("Animations"):WaitForChild("Parachute"),
		Target = self.animController
	}):Play()

	if parent then
		parent.Transparency = 0
		local deploy = parent:FindFirstChild("Deploy")

		if deploy and deploy:IsA("Sound") then
			EasySound.Play({
				id = deploy.SoundId,
				parent = parent,
				volume = deploy.Volume,
				destroyOnEnd = true,
				audioGroup = "Towers"
			})
		end
	end

	local magnitude = (cframe.Position - v2.Position).Magnitude
	local function updateTween(p)
		local lerped = cframe:Lerp(v2, p)
		local v4 = math.acos((lerped.LookVector:Dot(v2.LookVector))) * 0.5
		local v5 = v4 ~= v4 and 0 or v4
		self.Model:PivotTo(lerped * CFrame.Angles(0, 0, v5) * CFrame.Angles(math.rad(magnitude * (1 - p) * 0.5), 0, 0))
	end

	local function onFinished()
		if parent then
			parent.Transparency = 1
			local land = parent:FindFirstChild("Land")

			if land and land:IsA("Sound") then
				EasySound.Play({
					id = land.SoundId,
					parent = parent,
					volume = land.Volume,
					destroyOnEnd = true,
					audioGroup = "Towers"
				})
			end
		end

		v3:Stop()
	end

	local v4 = workspace:GetServerTimeNow() - data.spawnTime
	local tweenInfo = TweenInfo.new(landTime - v4, Enum.EasingStyle.Quad)
	NewTween(self.Model, tweenInfo, updateTween, onFinished)
end

function Animator:_doWalk()
	self._idleAnim:Stop()
	self._walkAnim:Play()
	local v = self.Speed / 3.5
	self._walkAnim:AdjustSpeed(v)
end

function Animator:_doIdle()
	self._walkAnim:Stop()

	if self._idleTrack == nil or not self._idleTrack.IsPlaying then
		self._idleTrack = self._idleAnim:Play()
	end
end

function Animator:_fire(p)
	local handle = self.Model.Weapon.MercRifle.Handle
	local start = handle.Start
	local fire = handle.Fire

	self:Face(p, TweenInfo.new(0.3))

	local v = self._soundPools[fire]

	if not v then
		local v2 = string.match(fire.SoundId or "", "%d+")
		local id = v2 and tonumber(v2)

		if id then
			v = SoundPool.new({
				id = id,
				parent = handle,
				size = 5,
				audioGroup = "Towers",
				timeScaled = true
			})

			self._soundPools[fire] = v
		end
	end

	local number = random:NextNumber(0.8, 1.2)

	if v then
		v:play({ playbackSpeed = number, volume = fire.Volume })
	else
		EasySound.Play({
			id = fire.SoundId,
			parent = handle,
			volume = fire.Volume,
			playbackSpeed = number,
			destroyOnEnd = true,
			audioGroup = "Towers"
		})
	end

	self._fireAnim:Play()
	EmitterManager.manualEmit(start)

	self:Bullet({
		Start = start.WorldPosition,
		End = p,
		Spread = 50,
		Speed = 140,
		Color = self.Model.Name == "Frost Legion" and Color3.fromRGB(73, 196, 253)
	})
end

return Animator