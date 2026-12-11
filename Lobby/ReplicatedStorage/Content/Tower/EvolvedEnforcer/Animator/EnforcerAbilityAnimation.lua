local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local BSpline = require(ReplicatedStorage.Shared.Modules.BSpline)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local FractalitySpring = require(ReplicatedStorage.Packages.FractalitySpring)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Sounds = require(script.Parent.Sounds)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local EvolvedEnforcer = ReplicatedStorage.Assets.ExtraTowerModels.EvolvedEnforcer

local random = Random.new()
local numberRange = NumberRange.new(-0.6108652381980153, 0.6108652381980153)
local numberRange2 = NumberRange.new(-0.7853981633974483, 0.7853981633974483)

local EnforcerAbilityAnimation = {}
EnforcerAbilityAnimation.__index = EnforcerAbilityAnimation

local function createFlightPath(params)
	local vector3 = Vector3.new(params.dropoffPos.X - params.pickupPos.X, 0, params.dropoffPos.Z - params.pickupPos.Z)

	local magnitude = vector3.Magnitude
	local v = not (vector3.Magnitude > 0.001) and Vector3.new(1, 0, 0) or vector3.Unit

	local v2 = params.pickupPos + Vector3.new(0, 7, 0)
	local v3 = params.dropoffPos + Vector3.new(0, 7, 0)
	local v4 = v2.Y + 18
	local v5 = v3.Y + 18
	local vectorToWorldSpace = CFrame.fromAxisAngle(
		Vector3.new(0, 1, 0),
		random:NextNumber(numberRange.Min, numberRange.Max)
	):VectorToWorldSpace(-v)
	local vectorToWorldSpace2 = CFrame.fromAxisAngle(
		Vector3.new(0, 1, 0),
		random:NextNumber(numberRange2.Min, numberRange2.Max)
	):VectorToWorldSpace(v)

	local v6 = v2 + vectorToWorldSpace * params.approachDistance
	local vector3_2 = Vector3.new(v6.X, v4, v6.Z)
	local v7 = v3 + vectorToWorldSpace2 * params.exitDistance
	local vector3_3 = Vector3.new(v7.X, v5, v7.Z)

	local v8 = v2.Y + (v4 - v2.Y) * 0.8
	local v9 = v3.Y + (v5 - v3.Y) * 0.8
	local lerped = vector3_2:Lerp(v2, 0.85)
	local vector3_4 = Vector3.new(lerped.X, v8, lerped.Z)
	local lerped2 = v3:Lerp(vector3_3, 0.15)
	local vector3_5 = Vector3.new(lerped2.X, v9, lerped2.Z)
	local v10 = math.min(magnitude * 0.15, 11.700000000000001)

	return BSpline.new({
		vector3_2,
		vector3_4,
		v2,
		v2,
		v2,
		v2:Lerp(v3, 0.15) + Vector3.new(0, 1, 0) * v10,
		v2:Lerp(v3, 0.85) + Vector3.new(0, 1, 0) * v10,
		v3,
		v3,
		v3,
		vector3_5,
		vector3_3
	}, 3, 96)
end

local function createHelicopterModel(skinName: string) -- 1 equivalent call inferred from this helper
	local clone = (EvolvedEnforcer:FindFirstChild(skinName) or EvolvedEnforcer.Default):Clone()
	clone.Parent = workspace.CurrentCamera
	return clone
end

local function createSounds(helicopterModel)
	local sounds = {}

	for k, v in Sounds.Helicopter do
		local id = v[helicopterModel.Name] or v.Default

		if id then
			sounds[k] = EasySound.Create({
				id = id,
				parent = helicopterModel.PrimaryPart,
				name = k,
				looped = k == "FlightLoop",
				audioGroup = "Towers",
				timeScaled = true
			})
		end
	end

	return sounds
end

function EnforcerAbilityAnimation.new(params)
	local object = setmetatable({}, EnforcerAbilityAnimation)

	object._params = params
	object._animationMaid = Maid.new()
	object._startPivot = params.towerModel:GetPivot()
	object._towerRotation = object._startPivot.Rotation
	object._destinationPivot = CFrame.new(params.dropoffPos) * object._towerRotation
	object._flightPath = createFlightPath(params)

	local solveLength = object._flightPath:SolveLength()
	local v = solveLength * object._flightPath:GetUniformProgress(2 / 9)
	local v2 = solveLength * object._flightPath:GetUniformProgress(7 / 9)
	object._approachDuration = v / params.helicopterSpeed
	object._transportDuration = math.max(
		(v2 - v) / (params.helicopterSpeed * params.transportSpeedMultiplier),
		params.minTransportDuration
	)

	object._exitDuration = (solveLength - v2) / params.helicopterSpeed

	object._animationProgress = 0
	object._hookProgress = 0
	object._noiseClock = 0
	object._lastPathPosition = nil
	object._lastFlatDirection = nil
	object._helicopterPositioned = false
	object._carryingTower = false
	object._landed = false
	object._destroyed = false
	object._animationThread = nil
	object._helicopterSpring = FractalitySpring.new(1, 3, CFrame.identity, CFrame.identity)
	object._towerSpring = FractalitySpring.new(1, 2.5, object._startPivot, object._startPivot)

	object:_setupHelicopter()
	object._animationMaid:Mark(object._flightPath)
	object._animationMaid:Mark(params.towerModel.Destroying:Connect(function()
		object:destroy()
	end))

	return object
end

function EnforcerAbilityAnimation:_setupHelicopter()
	local helicopterModel = createHelicopterModel(self._params.skinName) -- inferred equivalent call
	self._model = helicopterModel
	self._hookMotor = helicopterModel.Hook.HookMotor6D
	self._hookMotorInitialC0 = self._hookMotor.C0
	self._hookAttachmentOffset = helicopterModel:GetAttribute("HookAttachmentOffset") or Vector3.new(0, 0, 0)
	self._audioPlayers = createSounds(helicopterModel)

	self._flightTrack = helicopterModel.AnimationController.Animator:LoadAnimation(helicopterModel.Animations.Fly)
	self._flightTrack.Looped = true
	self._flightTrack.Priority = Enum.AnimationPriority.Movement
	self._flightTrack:Play(0.2)

	self._animationMaid:Mark(function()
		self._flightTrack:Stop(0.1)
		self._flightTrack:Destroy()

		for _, audioPlayer in self._audioPlayers do
			audioPlayer:Stop()
			EasySound.Destroy(audioPlayer)
		end

		helicopterModel:Destroy()
	end)
end

function EnforcerAbilityAnimation:playSound(p: string)
	local audioPlayer = self._audioPlayers[p]
	audioPlayer.TimePosition = 0
	audioPlayer:Play()
end

function EnforcerAbilityAnimation:_stepPath()
	local solvePosition = self._flightPath:SolvePosition(self._animationProgress)
	local hadPathPosition = self._lastPathPosition ~= nil
	local pathDelta = not self._lastPathPosition and Vector3.new(0, 0, 0) or solvePosition - self._lastPathPosition

	local vector3 = Vector3.new(pathDelta.X, 0, pathDelta.Z)
	local solveTangent = self._flightPath:SolveTangent(self._animationProgress)
	local vector3_2 = Vector3.new(solveTangent.X, 0, solveTangent.Z)
	local v

	if vector3.Magnitude > 0.01 then
		v = vector3.Unit
	elseif self._lastFlatDirection then
		v = self._lastFlatDirection
	else
		v = not (vector3_2.Magnitude > 0.00001) and Vector3.new(0, 0, 1) or vector3_2.Unit
	end

	self._hadPathPosition = hadPathPosition
	self._pathPosition = solvePosition
	self._pathDelta = pathDelta
	self._pathDirection = v
	self._lastPathPosition = solvePosition
	self._lastFlatDirection = v
end

function EnforcerAbilityAnimation:_stepHelicopter(p: number)
	local v = not self._hadPathPosition and 0 or math.clamp(1 - self._pathDelta.Magnitude / 0.5, 0, 1)

	self._noiseClock += p * 0.9
	local v2 = self._pathPosition + Vector3.new(
		math.noise(self._noiseClock, 0, 0),
		math.noise(0, self._noiseClock, 31),
		math.noise(47, 0, self._noiseClock)
	) * 0.45 * v

	local cframe = CFrame.lookAt(Vector3.new(0, 0, 0), self._pathDirection, Vector3.new(0, 1, 0))
	local vectorToObjectSpace = cframe:VectorToObjectSpace(self._pathDelta)

	local v3 = math.clamp(
		math.max(0, -vectorToObjectSpace.Z) * 2.5 - vectorToObjectSpace.Y * 0.5 * 2.5,
		-0.20943951023931956,
		0.20943951023931956
	)
	local v4 = math.clamp(vectorToObjectSpace.X * 2.5, -0.20943951023931956, 0.20943951023931956)
	local v5 = cframe.Rotation * CFrame.Angles(-v3, 0, -v4)

	if not self._helicopterPositioned then
		self._helicopterPositioned = true
		self._helicopterSpring:setPosition(v5)
	end

	self._helicopterSpring:setGoal(v5)

	self._helicopterCFrame = CFrame.new(v2) * self._helicopterSpring:step(p).Rotation
	self._model:PivotTo(self._helicopterCFrame)
end

function EnforcerAbilityAnimation:_stepTower(p: number)
	local towerModel = self._params.towerModel

	if not towerModel.Parent then
		return
	end

	if self._carryingTower then
		self._towerSpring:setGoal(CFrame.new(self._helicopterCFrame.Position + -Vector3.new(0, 7, 0)) * self._towerRotation)

		towerModel:PivotTo(self._towerSpring:step(p))
	end

	local v = self._carryingTower and 1 or self._hookProgress

	if v <= 0 then
		return
	end

	local part0 = self._hookMotor.Part0
	local transform = self._hookMotor.Transform

	local rotation = (part0.CFrame * self._hookMotorInitialC0 * transform * self._hookMotor.C1:Inverse()).Rotation

	local vectorToWorldSpace = self._helicopterCFrame:VectorToWorldSpace(self._hookAttachmentOffset)
	local v2 = CFrame.new(towerModel:GetPivot().Position + vectorToWorldSpace) * rotation

	local v3 = part0.CFrame:ToObjectSpace(v2) * self._hookMotor.C1 * transform:Inverse()
	local v4 = v * v * (3 - 2 * v)
	self._hookMotor.C0 = self._hookMotorInitialC0:Lerp(v3, v4)
end

function EnforcerAbilityAnimation:_stepAnimation(p: number)
	self:_stepPath()
	self:_stepHelicopter(p)
	self:_stepTower(p)
end

function EnforcerAbilityAnimation:_advanceAnimation(p: number, p2: number, _)
	local animationProgress = self._animationProgress
	local v = 0

	repeat
		local v2 = RunService.RenderStepped:Wait() / TimescaleUtilities.GetScaledTime(1)
		v = math.min(v + v2, p2)
		local v3 = not (p2 > 0) and 1 or v / p2
		self._animationProgress = animationProgress + (p - animationProgress) * v3
		self:_stepAnimation(v2)
	until p2 <= v
end

function EnforcerAbilityAnimation:_advanceHook(p: number, p2: number)
	local hookProgress = self._hookProgress
	local v = 0

	repeat
		local v2 = RunService.RenderStepped:Wait() / TimescaleUtilities.GetScaledTime(1)
		v = math.min(v + v2, p2)
		local value = TweenService:GetValue(
			not (p2 > 0) and 1 or v / p2,
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut
		)
		self._hookProgress = hookProgress + (p - hookProgress) * value
		self:_stepAnimation(v2)
	until p2 <= v
end

function EnforcerAbilityAnimation:_run()
	self:_stepAnimation(0)
	self:playSound("FlightLoop")

	self:_advanceAnimation(2 / 9, self._approachDuration)

	self:playSound("RopeDrop")
	self:_advanceHook(1, self._params.hoverDuration)
	self:playSound("TowerPickUp")
	self._carryingTower = true

	self:_advanceAnimation(7 / 9, self._transportDuration)

	self._carryingTower = false
	self._params.towerModel:PivotTo(self._destinationPivot)
	self._landed = true
	self:playSound("TowerDropOff")

	self:_advanceHook(0, self._params.hoverDuration)
	self:_advanceAnimation(1, self._exitDuration)
end

function EnforcerAbilityAnimation:play()
	self._animationThread = coroutine.create(function()
		local success, result = pcall(self._run, self)

		if not success then
			warn("[EvolvedEnforcer.EnforcerAbilityAnimation] Animation failed", result)
		end

		self:destroy()
	end)
	task.spawn(self._animationThread)
end

function EnforcerAbilityAnimation:cancel()
	local animationThread = self._animationThread

	if animationThread and animationThread ~= coroutine.running() and coroutine.status(animationThread) ~= "dead" then
		task.cancel(animationThread)
	end
end

function EnforcerAbilityAnimation:destroy()
	if self._destroyed then
		return
	end

	self._destroyed = true
	self:cancel()

	local towerModel = self._params.towerModel

	if not self._landed and towerModel.Parent then
		towerModel:PivotTo(self._startPivot)
	end

	if self._hookMotor.Parent then
		self._hookMotor.C0 = self._hookMotorInitialC0
	end

	self._animationMaid:Sweep()
end

return EnforcerAbilityAnimation