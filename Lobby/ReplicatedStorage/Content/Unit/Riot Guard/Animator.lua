local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local NewTween = require(ReplicatedStorage.Shared.Modules.NewTween)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:FindFirstChild("Animations")

	self.animController = self.Model:FindFirstChild("AnimationController")
	self._walkAnim = Animation.new({
		Track = animations:WaitForChild("Walk"),
		Target = self.animController
	})

	self._runAnim = Animation.new({
		Track = animations:WaitForChild("Run"),
		Target = self.animController
	})

	self._attackAnim = Animation.new({
		Track = animations:WaitForChild("Attack"),
		Target = self.animController
	})

	self._idleAnim = Animation.new({
		Track = animations:WaitForChild("Idle"),
		Target = self.animController,
		IgnorePriority = true
	})

	self._animBlendConn = nil

	self.Executables = {
		AttackState = function(flag: boolean)
			if flag then
				self:_doIdle()
			else
				self:_doWalk()
			end
		end,
		Death = function()
			self.Dead = true

			if self._animBlendConn then
				self._animBlendConn:Disconnect()
				self._animBlendConn = nil
			end

			self._walkAnim:Stop()
			self._runAnim:Stop()
			self._idleAnim:Stop()
			self:_toggleDashParticles(false)

			Animation.new({ Track = animations.Death, Target = self.animController }):Play()

			self.Model.HumanoidRootPart.Death:Play()
		end,
		Attack = function(vector3: Vector3, flag: boolean)
			self:_attack(vector3)

			if flag then
				local chargedHit = self.Model.HumanoidRootPart.ChargedHit
				EmitterManager.manualEmit(chargedHit)
				self.Model.HumanoidRootPart.ChargedHit.Sound:Play()
			end
		end
	}

	local airdropData = self.Replicator.State.airdropData

	if airdropData then
		self:spawnAnimation(airdropData)
	else
		self:_doWalk()
	end
end

function Animator:spawnAnimation(data)
	local landTime = data.landTime
	local path = self.Path
	local scalar = path:GetScalar(self.PathDistance)
	local scalar2 = path:GetScalar(self.PathDistance - 0.1)
	local humanoidRootPart = self.Model:WaitForChild("HumanoidRootPart")
	local v

	if self.Model.Name == "Frost Legion" then
		v = false
	else
		v = self.Model:FindFirstChild("Parachute")
	end

	local v2 = -humanoidRootPart.HeightOffset.Position

	local v3 = CFrame.lookAt(scalar, scalar2) * CFrame.new(v2)
	local position = v3.Position
	local cframe = CFrame.lookAt(data.dropPosition, (Vector3.new(position.X, data.dropPosition.Y, position.Z)))

	self.Model:PivotTo(cframe)

	local v4 = Animation.new({
		Track = self.Model:WaitForChild("Animations"):WaitForChild("Parachute"),
		Target = self.animController
	}):Play()

	if v then
		v.Transparency = 0
		v.Deploy:Play()
	end

	local magnitude = (cframe.Position - v3.Position).Magnitude
	local function updateTween(p)
		local lerped = cframe:Lerp(v3, p)
		local v5 = math.acos((lerped.LookVector:Dot(v3.LookVector))) * 0.5
		local v6 = v5 ~= v5 and 0 or v5
		self.Model:PivotTo(lerped * CFrame.Angles(0, 0, v6) * CFrame.Angles(math.rad(magnitude * (1 - p) * 0.5), 0, 0))
	end

	local function onFinished()
		if v then
			v.Transparency = 1
			v.Land:Play()
		end

		v4:Stop()
	end

	local v5 = workspace:GetServerTimeNow() - data.spawnTime
	local tweenInfo = TweenInfo.new(landTime - v5, Enum.EasingStyle.Quad)
	NewTween(self.Model, tweenInfo, updateTween, onFinished)
end

function Animator:_doIdle()
	if self._animBlendConn then
		self._animBlendConn:Disconnect()
		self._animBlendConn = nil
	end

	self._walkAnim:AdjustWeight(0.0001)
	self._walkAnim:Stop()
	self._runAnim:AdjustWeight(0.0001)
	self._runAnim:Stop()

	self._idleAnim:Play()
	self:_toggleDashParticles(false)
end

function Animator:_doWalk()
	if self._animBlendConn then
		return
	end

	self._idleAnim:Stop()
	self._walkAnim:Play()
	self._runAnim:Play()

	self._animBlendConn = RunService.RenderStepped:Connect(function()
		local v = math.clamp(self.Speed / 7, 0.0001, 0.9999)
		self._walkAnim:AdjustSpeed(v)
		self._runAnim:AdjustSpeed(v)

		local maxSpeed = self.Stats.Attributes.MaxSpeed
		local v2 = self.Speed / maxSpeed
		self._walkAnim:AdjustWeight(1 - v2)
		self._runAnim:AdjustWeight(v2)

		self:_toggleDashParticles(v2 > 0.9)
	end)
end

function Animator:_attack(vector3: Vector3)
	self:Face(vector3, TweenInfo.new(0.3))

	self._attackAnim:Play()
end

function Animator:_toggleDashParticles(enabled: boolean)
	if not self.Model.PrimaryPart then
		return
	end

	if self.Model.PrimaryPart:FindFirstChild("Dash") then
		self.Model.PrimaryPart.Dash.Enabled = enabled
		return
	end

	if not self.Model.PrimaryPart:FindFirstChild("DashUpgrades") then
		return
	end

	local upgrade = self.Upgrade
	local folder = self.Model.PrimaryPart.DashUpgrades:FindFirstChild(upgrade)

	if folder then
		for _, effect in folder:GetDescendants() do
			if effect:IsA("ParticleEmitter") or effect:IsA("Trail") then
				effect.Enabled = enabled
			end
		end
	end
end

function Animator:Remove()
	if self._animBlendConn then
		self._animBlendConn:Disconnect()
		self._animBlendConn = nil
	end
end

return Animator