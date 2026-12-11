local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local LandmineAnimator = {}
LandmineAnimator.__index = LandmineAnimator

local function setTransparency(folder, transparency: number)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") or part.Locked then
			continue
		end

		part.Transparency = transparency
	end
end

function LandmineAnimator.new(trapData)
	local class = {}
	setmetatable(class, LandmineAnimator)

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
	class.stats = trapData.trapStats

	class._spring = SpringClass.new(0, 0.6, 15)
	class._originalSize = class.root.Size
	class._sizeThread = nil
	class._soundPools = {}

	return class
end

function LandmineAnimator:_createModel()
	local clone

	if self.trapData.level == 4 then
		clone = self.trapData.towerModel.Weapon.C4:Clone()
	else
		clone = self.trapData.towerModel.Weapon.Landmine:Clone()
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

function LandmineAnimator:_updateSize()
	if self._spring.v ~= 0 then
		local main = self.model:FindFirstChild("Main")

		if main == nil then
			self._sizeThread:Disconnect()
			return
		end

		local v = math.clamp(self._spring.p, -0.99, 2)

		if self.fbxModel then
			self.root.Size = self.rootScale * (v + 1)
		else
			self.model:ScaleTo(v + 1)
		end

		main.Position = self.rawPosition + Vector3.new(0, main.Size.Y / 2, 0)
	end
end

function LandmineAnimator:landEffect()
	self._spring.v = self._spring.v + 1.5

	self._sizeThread = RunService.RenderStepped:Connect(function()
		self:_updateSize()
	end)
	task.spawn(function()
		TimescaleUtilities.Wait(1)

		if self._sizeThread then
			self._sizeThread:Disconnect()
			self._sizeThread = nil
		end
	end)

	task.spawn(function()
		local sound = self.model:WaitForChild("Main"):FindFirstChild("Sound")

		if sound and sound:IsA("Sound") then
			local v = self._soundPools[sound]

			if not v then
				v = SoundPool.new({
					id = sound.SoundId,
					sound = sound,
					parent = sound.Parent,
					volume = sound.Volume,
					maxInstances = 2,
					timeScaled = true
				})

				self._soundPools[sound] = v
			end

			sound.SoundGroup = SoundService:FindFirstChild("Towers")
			v:play({
				playbackSpeed = 0.95 + math.random() * 0.1,
				volume = sound.Volume * 0.5
			})
		end
	end)
end

function LandmineAnimator:getRotationMod()
	local v = tick() - self.lastTick
	self.lastTick = tick()
	self.rotation += 600 * v * GameState.TimeScale

	return CFrame.Angles(0, math.rad(self.rotation), 0) * self:getPlacementRotation()
end

function LandmineAnimator:getPlacementRotation()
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

function LandmineAnimator:getFinalCFrame()
	return CFrame.new(self.position) * CFrame.Angles(0, self.rotation, 0) * self:getPlacementRotation()
end

function LandmineAnimator.enableModel(p)
	setTransparency(p.model, 0)
	p.model.Parent = workspace
end

local function playExplosion(instance, position: Vector3, radius: number)
	local vfx = instance:FindFirstChild("VFX")

	if not vfx then
		EffectsController.Explosion({
			Position = position - instance.Floor.Position,
			Radius = radius
		})

		return
	end

	local v = radius / (vfx:GetExtentsSize().Magnitude / 2)

	local clone = vfx:Clone()
	clone:ScaleTo(v)
	clone.PrimaryPart.Position = position
	clone.Parent = workspace.Terrain

	EmitterManager.manualEmit(clone)

	TimescaleUtilities.CleanUp(clone, 5)
end

function LandmineAnimator.explodeFromTower(instance, flag: boolean, p: number, position: Vector3, radius: number)
	local weapon = instance:FindFirstChild("Weapon")
	local child = weapon and weapon:FindFirstChild(p == 4 and "C4" or "Landmine")

	if not child then
		return
	end

	local v

	if flag then
		v = child:FindFirstChild("Main")
	else
		v = child.PrimaryPart
	end

	playExplosion(v, position, radius)
end

function LandmineAnimator:onTriggered(radius: number)
	playExplosion(self.root, self.rawPosition, radius)

	if not self.root:FindFirstChild("VFX") then
		local main = self.model:FindFirstChild("Main")
		local sound = main and main:FindFirstChild("Sound")

		if main and sound and sound:IsA("Sound") then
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
				playbackSpeed = GameState.TimeScale * (0.95 + math.random() * 0.1)
			})
		end
	end
end

function LandmineAnimator:Destroy()
	for _, soundPool in pairs(self._soundPools) do
		soundPool:destroy()
	end

	if self._sizeThread then
		self._sizeThread:Disconnect()
		self._sizeThread = nil
	end

	self.model:Destroy()
end

return LandmineAnimator