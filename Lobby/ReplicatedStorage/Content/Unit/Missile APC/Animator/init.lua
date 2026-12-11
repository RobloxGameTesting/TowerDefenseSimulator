local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Sift = require(ReplicatedStorage.Packages.Sift)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local module = require("@self/MissileApcSkinConfig")

local Animator = {}
Animator.__index = Animator

function Animator:_getModelConfig()
	return self.Model:FindFirstChild("Configuration")
end

function Animator:_aimJoint(instance, cframe: CFrame)
	local v = self._originalCFrames[instance]

	if not v then
		v = instance:IsA("Bone") and instance.CFrame or instance.C0
		self._originalCFrames[instance] = v
	end

	if self._resetAimThreads[instance] then
		task.cancel(self._resetAimThreads[instance])
		self._resetAimThreads[instance] = nil
	end

	if self._resetTweens[instance] then
		self._resetTweens[instance]:Cancel()
		self._resetTweens[instance] = nil
	end

	local v2 = v * cframe

	if instance:IsA("Bone") then
		instance.CFrame = v2
	elseif instance:IsA("Motor6D") then
		instance.C0 = v2
	end

	self._resetAimThreads[instance] = TimescaleUtilities.Delay(4, function()
		if self:IsAlive() then
			local v3 = instance:IsA("Bone") and { CFrame = v } or { C0 = v }
			local tween = TweenService:Create(instance, TweenInfo.new(1), v3)
			tween:Play()

			self._resetTweens[instance] = tween
		end
	end)
end

function Animator:_aimHorizontal(p, p2)
	local primaryPart = self.Model.PrimaryPart
	local lookVector = primaryPart.CFrame.lookVector
	local unit = (p - primaryPart.Position).Unit

	local v = math.deg(math.atan2(lookVector.Z, lookVector.X) - math.atan2(unit.Z, unit.X)) * 0.017453292519943295
	self:_aimJoint(p2, (CFrame.Angles(0, v, 0)))
end

function Animator:_aimVertical(data, p)
	local v = ItemDrop.StepWithGV(
		data.start,
		data.goal,
		0.5,
		data.gravity,
		data.velocity,
		ItemDrop.GetNominalTimeToDestinationWithGV(data.start, data.goal, data.gravity, data.velocity)
	)

	local v2 = math.atan2((self.Model.PrimaryPart.Position - v).magnitude, (data.start - data.goal).magnitude) * 2
	self:_aimJoint(p, (CFrame.Angles(v2, 0, 0)))
end

function Animator:_fireMissile(data, p: number)
	local name = self.Model.Name
	local modelConfig = self:_getModelConfig()
	local v, v2, v3, v4, v5

	if modelConfig then
		v = modelConfig.Y_Pivot.Value
		v2 = modelConfig.X_Pivot.Value
		v3 = modelConfig.FireSound.Value
		v4 = modelConfig.FireEffects[tostring(p)].Value
		v5 = modelConfig.Missiles[tostring(p)].Value
	else
		v = self.Model.Chasis.HeadRotate
		v2 = self.Model.Weapon.Head.AimAt
		v3 = self.Model.Weapon.Head.Fire
		v4 = self.Model.Weapon.Head:FindFirstChild("Start" .. p)
		v5 = self.Model.Weapon.Rockets["Rocket" .. p]
	end

	self:_aimHorizontal(data.goal, v)
	self:_aimVertical(data, v2)

	EasySound.Play({
		id = v3.SoundId,
		parent = v3.Parent,
		volume = v3.Volume,
		destroyOnEnd = true,
		audioGroup = "Towers"
	})

	EmitterManager.manualEmit(v4)

	local clone = v5:Clone()

	if self.Model.Name == "Werewolf" then
		clone.Head:Destroy()
	end

	EmitterManager.toggle(clone, true, "Trail")

	clone.Parent = workspace.Trash
	clone.Anchored = true
	clone.CFrame = CFrame.new(data.start)
	clone.CanCollide = false
	clone.CanQuery = false

	ItemDrop.Drop(
		v4.WorldPosition,
		data.goal,
		clone,
		data.dtMultiplier,
		data.gravity,
		data.velocity,
		function(_, p2, p3)
			CFrame.new()
			local cframe = CFrame.lookAt(p2, p3)

			return (cframe - cframe.Position) * CFrame.Angles(0, 3.141592653589793, 0)
		end
	):andThen(function()
		local goal = data.goal

		clone.Transparency = 1
		Debris:AddItem(clone, 1)

		local v6 = module.Overrides.MissileExplosion[name]

		if v6 then
			v6(self, data.radius, data.goal)
			return
		end

		local missileExplosion = module.MissileExplosions[name]

		if missileExplosion then
			EmitterManager.Emit(
				missileExplosion.Name or "ImpactExplosion",
				CFrame.new(goal),
				data.radius * (missileExplosion.Scale or 1)
			)
		else
			EffectsController.Explosion({ Position = goal, Radius = data.radius })
		end
	end)

	if not module.IgnoreReload[name] then
		v5.Transparency = 1

		if p == 4 then
			self:Delay(1)

			if not self:IsAlive() then
				return
			end

			local v6

			if modelConfig then
				v6 = Sift.Array.map(modelConfig.Missiles:GetChildren(), function(p2)
					return p2.Value
				end)
			else
				v6 = self.Model.Weapon.Rockets:GetChildren()
			end

			for _, v7 in v6 do
				v7.Transparency = 0
			end
		end
	end
end

function Animator:Initialize()
	local name = self.Model.Name
	local primaryPart = self.Model.PrimaryPart
	local drive = primaryPart:FindFirstChild("Drive")

	self._originalCFrames = {}
	self._resetTweens = {}
	self._resetAimThreads = {}

	if drive then
		EasySound.Play({
			id = drive.SoundId,
			parent = self.Model.HumanoidRootPart,
			volume = drive.Volume,
			looped = true,
			audioGroup = "Towers",
			playbackSpeed = drive.PlaybackSpeed or 1
		})
	end

	Animation.new({
		Track = self.Model:WaitForChild("Animations"):WaitForChild("Walk"),
		Target = self.Model:WaitForChild("AnimationController")
	}):Play()

	self.Executables = {
		Missile = function(p, p2: number)
			if not self:IsAlive() then
				return
			end

			self:_fireMissile(p, p2)
		end,
		Death = function()
			local v = module.Overrides.DeathExplosion[name]

			if v then
				v(self)
			else
				local v2 = module.DeathExplosion[name]
				EmitterManager.Emit(v2 and v2.Name or "LargeExplosion", primaryPart.CFrame, v2 and v2.Scale or 4)
			end

			for _, resetAimThread in self._resetAimThreads do
				task.cancel(resetAimThread)
			end

			for _, resetTween in self._resetTweens do
				resetTween:Cancel()
			end
		end
	}
end

return Animator