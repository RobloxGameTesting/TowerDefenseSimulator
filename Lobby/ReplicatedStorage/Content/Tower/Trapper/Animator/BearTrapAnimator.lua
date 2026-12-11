local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local SoundPool = require(ReplicatedStorage.Shared.Modules.SoundPool)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local BearTrapAnimator = {}
BearTrapAnimator.__index = BearTrapAnimator

local function setTransparency(folder, transparency: number)
	for _, part in ipairs(folder:GetDescendants()) do
		if not part:IsA("BasePart") or part.Locked then
			continue
		end

		part.Transparency = transparency
	end
end

function BearTrapAnimator.new(trapData)
	local class = {}
	setmetatable(class, BearTrapAnimator)

	class.fbxModel = trapData.fbxModel == true
	class.trapData = trapData
	class.model = class:_createModel()
	class.rotation = 0
	class.lastTick = tick()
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

	if not class.fbxModel then
		class._clawMotor = class.model:WaitForChild("Main"):WaitForChild("Claw")
		class._origClawC0 = class._clawMotor.C0
	end

	class._spring = SpringClass.new(0, 0.6, 15)
	class._originalSize = class.root.Size
	class._sizeThread = nil
	class._soundPools = {}

	return class
end

function BearTrapAnimator:_createModel()
	local clone = self.trapData.towerModel.Weapon.BearTrap:Clone()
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

function BearTrapAnimator:_updateSize()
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

function BearTrapAnimator:_playSound()
	local main = self.model:FindFirstChild("Main")
	local sound = main and main:FindFirstChild("Sound")

	if sound and sound:IsA("Sound") then
		local v = self._soundPools[sound]

		if not v then
			v = SoundPool.new({
				id = sound.SoundId,
				sound = sound,
				parent = sound.Parent,
				maxInstances = 3,
				timeScaled = true
			})

			self._soundPools[sound] = v
		end

		v:play({
			playbackSpeed = 0.95 + math.random() * 0.1
		})
	end
end

function BearTrapAnimator:landEffect()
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
end

function BearTrapAnimator.enableModel(p)
	setTransparency(p.model, 0)
	p.model.Parent = workspace
end

function BearTrapAnimator:getRotationMod()
	local v = tick() - self.lastTick
	self.lastTick = tick()
	self.rotation += 600 * v * GameState.TimeScale

	return CFrame.Angles(0, math.rad(self.rotation), 0) * self:getPlacementRotation()
end

function BearTrapAnimator:getPlacementRotation()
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

function BearTrapAnimator:getFinalCFrame()
	return CFrame.new(self.position) * CFrame.Angles(0, self.rotation, 0) * self:getPlacementRotation()
end

function BearTrapAnimator:onTriggered()
	self:_playSound()

	if not self._clawMotor then
		return
	end

	local tweenInfo = TweenInfo.new(0.15 / GameState.TimeScale, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	TweenService:Create(self._clawMotor, tweenInfo, {
		C0 = self._origClawC0 * CFrame.Angles(-2.007128639793479, 0, 0)
	}):Play()
end

function BearTrapAnimator:Destroy()
	for _, soundPool in pairs(self._soundPools) do
		soundPool:destroy()
	end

	if self._sizeThread then
		self._sizeThread:Disconnect()
		self._sizeThread = nil
	end

	TimescaleUtilities.Wait(0.5)

	self.model:Destroy()
end

return BearTrapAnimator