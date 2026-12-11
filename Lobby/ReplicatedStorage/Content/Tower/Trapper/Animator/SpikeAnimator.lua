local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local SpikeAnimator = {}
SpikeAnimator.__index = SpikeAnimator

local function setTransparency(folder, transparency: number)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") or part.Locked then
			continue
		end

		part.Transparency = transparency
	end
end

function SpikeAnimator.new(trapData)
	local class = {}
	setmetatable(class, SpikeAnimator)

	class.fbxModel = trapData.fbxModel == true
	class.trapData = trapData
	class.rotation = 0
	class.lastTick = tick()
	class.model = class:_createModel()
	local root

	if class.fbxModel then
		root = class.model:FindFirstChild("Main")
	else
		root = class.model.PrimaryPart
	end

	class.root = root
	class.rootScale = not class.fbxModel and 1 or class.root.Size
	class.position = trapData.position - class.root.Floor.Position
	class.rawPosition = trapData.position

	class._spring = SpringClass.new(0, 0.6, 15)
	class._originalSize = class.root.Size
	class._sizeScale = 1
	class._sizeThread = nil

	local configuration = class.model:FindFirstChildWhichIsA("Configuration")
	local landEffectScale = configuration and configuration:FindFirstChild("LandEffectScale")

	if landEffectScale and landEffectScale:IsA("NumberValue") then
		class._sizeScale = landEffectScale.Value
	end

	class._soundPools = {}
	class._maid = {}

	return class
end

function SpikeAnimator:_createModel()
	local clone

	if self.trapData.level < 2 then
		clone = self.trapData.towerModel.Weapon.SingleSpike:Clone()
	else
		clone = self.trapData.towerModel.Weapon.QuadSpike:Clone()
	end

	local v

	if self.fbxModel then
		v = clone:FindFirstChild("Main")
	else
		v = clone.PrimaryPart
	end

	v.Anchored = true
	local v2

	if self.fbxModel then
		v2 = v:FindFirstChildWhichIsA("RigidConstraint", true) or v:FindFirstChildOfClass("Motor6D")
	else
		v2 = v:FindFirstChild("Handle")
	end

	v2:Destroy()

	return clone
end

function SpikeAnimator:_updateSize()
	if self._spring.v ~= 0 then
		local main = self.model:FindFirstChild("Main")

		if main == nil then
			self._sizeThread:Disconnect()
			return
		end

		local v = math.clamp(self._spring.p, -0.99, 2)
		local v2 = self._originalSize.Y * (v * -2 + 1) * self._sizeScale
		local v3 = self._originalSize.X * (v + 1) * self._sizeScale

		main.Size = Vector3.new(v3, v2, v3)
		main.Position = self.rawPosition + Vector3.new(0, main.Size.Y / 2, 0)
	end
end

function SpikeAnimator:getRotationMod()
	local v = tick() - self.lastTick
	self.lastTick = tick()
	self.rotation += 600 * v * GameState.TimeScale

	return CFrame.Angles(0, math.rad(self.rotation), 0) * self:getPlacementRotation()
end

function SpikeAnimator:getPlacementRotation()
	local cframe = CFrame.new()

	if not self.fbxModel then
		return cframe
	end

	local configuration = self.model:FindFirstChildWhichIsA("Configuration")
	local placementRotation = configuration and configuration:FindFirstChild("PlacementRotation")

	if placementRotation and placementRotation:IsA("Vector3Value") then
		cframe = CFrame.Angles(
			math.rad(placementRotation.Value.X),
			math.rad(placementRotation.Value.Y),
			(math.rad(placementRotation.Value.Z))
		)
	end

	return cframe
end

function SpikeAnimator:getFinalCFrame()
	return CFrame.new(self.position) * CFrame.Angles(0, self.rotation, 0) * self:getPlacementRotation()
end

function SpikeAnimator:landEffect()
	self._spring.v = self._spring.v + 5
	self._sizeThread = RunService.RenderStepped:Connect(function()
		self:_updateSize()
	end)
end

function SpikeAnimator.enableModel(p)
	setTransparency(p.model, 0)
	p.model.Parent = workspace
end

function SpikeAnimator:onTriggered(p: number, p2: number)
	self._sizeScale = 1 - (1 - p / p2) / 3
	self._spring.v = self._spring.v + 3

	local sound = self.root:FindFirstChild("Sound")

	if sound and sound:IsA("Sound") then
		local v = self._soundPools[sound]

		if not v then
			v = SoundPool.new({
				id = sound.SoundId,
				sound = sound,
				parent = sound.Parent,
				maxInstances = 4,
				timeScaled = true
			})

			self._soundPools[sound] = v
		end

		v:play({
			playbackSpeed = 0.95 + math.random() * 0.1
		})
	end

	local vfx = self.root:FindFirstChild("VFX")

	if vfx then
		EmitterManager.manualEmit(vfx)
	else
		EmitterManager.Emit("SpikeHit", CFrame.new(self.position), nil, nil, sound == nil)
	end
end

function SpikeAnimator:Destroy()
	for _, soundPool in pairs(self._soundPools) do
		soundPool:destroy()
	end

	if self._sizeThread then
		self._sizeThread:Disconnect()
		self._sizeThread = nil
	end

	TweenService:Create(
		self.model:WaitForChild("Main"),
		TweenInfo.new(0.1 / GameState.TimeScale, Enum.EasingStyle.Linear),
		{ Size = Vector3.new(0.01, 0.01, 0.01), Position = self.rawPosition }
	):Play()

	TimescaleUtilities.CleanUp(self.model, 0.1)
end

return SpikeAnimator