local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local module = require("@self/FrostChampionAnimatorStates")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local FractalitySpring = require(ReplicatedStorage.Packages.FractalitySpring)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animator = self.Model:WaitForChild("AnimationController"):WaitForChild("Animator")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in animations:GetChildren() do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animator,
			Preload = true
		})
	end

	self._upperTorsoBone = self.Model.UpperTorsoBone.Value
	self._upperRightArmBone = self.Model.UpperArmBone_R.Value
	self._neckBone = self.Model.NeckBone.Value
	self._bannerAimSpring = FractalitySpring.new(1, 1, CFrame.identity, CFrame.identity)

	self.Maid:Mark(RunService.PreRender:Connect(function(dt: number)
		self:_updateBannerAim(dt)
	end))

	for _, v in module do
		self._stateManager:addState(v)
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end,
		AreaIndicator = function(p: number, vector3: Vector3, p2: number, color: Color3?)
			self:_showAreaIndicator(p, vector3, p2, color)
		end
	}

	self._stateManager:changeState("Walking", self)
end

function Animator:_updateBannerAim(p: number)
	local cframe = self._bannerAimSpring:step(p * GameState.TimeScale)
	local v = select(1, cframe:ToEulerAnglesXYZ()) / 2
	local rightVector = self.Model.PrimaryPart.CFrame.RightVector

	local vectorToObjectSpace = self._upperTorsoBone.TransformedWorldCFrame:VectorToObjectSpace(rightVector)

	local vectorToObjectSpace2 = self._upperRightArmBone.TransformedWorldCFrame:VectorToObjectSpace(rightVector)
	local vectorToObjectSpace3 = self._neckBone.TransformedWorldCFrame:VectorToObjectSpace(rightVector)
	self._upperTorsoBone.Transform *= CFrame.fromAxisAngle(vectorToObjectSpace, v)
	self._upperRightArmBone.Transform *= CFrame.fromAxisAngle(vectorToObjectSpace2, v)
	self._neckBone.Transform *= CFrame.fromAxisAngle(vectorToObjectSpace3, v)
end

function Animator:_showAreaIndicator(radius: number, position: Vector3, duration: number, color: Color3?)
	local guid = HttpService:GenerateGUID(false)

	AreaIndicatorStore.create(guid, {
		type = "full",
		radius = radius,
		color3 = color or Color3.fromRGB(255, 0, 64),
		position = position,
		tweenInfo = TweenInfo.new(duration),
		lifeTime = duration,
		fadeInTime = 0.5
	})

	self:Wait(duration + 0.25)

	AreaIndicatorStore.remove(guid)
end

return Animator