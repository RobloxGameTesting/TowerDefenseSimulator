local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local v = {
	ChainsawLoop = 111347561656148,
	MinigunLoop = 72489899845947,
	MissileLoop = 89426100983235,
	Drive = 16798941818
}

local _ = {
	ChainsawIntro = 118299768927070,
	ChainsawOutro = 108391628339605,
	MinigunIntro = 137081029360001,
	MinigunOutro = 134787782657711,
	MissileIntro = 82225998249777,
	MissileOutro = 81513641587574,
	Death = 113786415577894
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self.stateManager = StateManager.new()
	self.animations = {}
	self.sounds = {}

	for _, child in animations:GetChildren(), nil, nil do
		local v2 = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v2
	end

	for k, id in v do
		local v2 = EasySound.Create({
			id = id,
			name = k,
			parent = self.Model.PrimaryPart,
			volume = 0.5,
			looped = true,
			soundGroupName = "Enemies"
		})

		self.sounds[k] = v2
	end

	self.Maid:Mark(function()
		for _, sound in pairs(self.sounds) do
			EasySound.Destroy(sound)
		end

		self.sounds = {}
	end)

	local DuckyD00MAnimatorStates = require(script:WaitForChild("DuckyD00MAnimatorStates"))
	self.stateManager:addStates(DuckyD00MAnimatorStates)
	self.stateManager:changeState("Walk", self)

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end
	}
end

function Animator.CreateAreaIndicator(_, data)
	local areaIndicator = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(areaIndicator, {
		type = data.angle < 360 and "normal" or "full",
		radius = data.radius,
		initialAngle = data.angle < 360 and 0 or false,
		desiredAngle = data.angle < 360 and data.angle,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = data.angle < 360 and data.cframe,
		position = data.angle == 360 and data.cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.openTime
	})

	TimescaleUtilities.Delay(data.openTime + 1, function()
		AreaIndicatorStore.remove(areaIndicator)
	end)

	return areaIndicator
end

return Animator