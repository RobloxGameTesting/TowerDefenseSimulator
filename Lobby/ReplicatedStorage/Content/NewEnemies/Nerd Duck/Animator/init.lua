local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local nerdDuck = ReplicatedStorage.Assets.Effects.Mob["Nerd Duck"]

local Animator = {}
Animator.__index = Animator

local v = {
	HopIntro = 108581975852102,
	HopOutro = 112569240137321,
	StampedeLoop = 111636083525872,
	StampedeIntro = 82381585897393,
	StampedeOutro = 108980494218765,
	NerdRage = 87446449966442,
	Discharge = 78542712493501,
	CancelDischarge = 120384337261313,
	Death = 128905867258280,
	BlastAttack = 115282267758251,
	RepositionIntro = 76305525488821,
	RepositionLoop = 117906386644914,
	RepositionOutro = 96148388400236,
	StunAttack = 133758821839826,
	CancelStunOutro = 76386316164972,
	CancelStunIntro = 134354349270659,
	CancelStunLoop = 114329231822348,
	Explosion = 102372973056415,
	Stomp1 = 122951957455284,
	Stomp2 = 101303542279242
}

function Animator:Initialize()
	local animations = self.Model.Animations

	self.stateManager = StateManager.new()

	local NerdDuckAnimatorStates = require(script:WaitForChild("NerdDuckAnimatorStates"))
	self.stateManager:addStates(NerdDuckAnimatorStates)

	self.animations = {}
	self.sounds = {}

	task.defer(function()
		self.WalkTrack:GetMarkerReachedSignal("Stomp"):Connect(function()
			local sound = self.sounds["Stomp" .. math.random(1, 2)]

			if sound then
				sound:Play()
			end
		end)
	end)

	for _, child in animations:GetChildren() do
		local v2 = Animation.new({
			Track = child,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v2
	end

	for k, id in v do
		local v2 = EasySound.Create({
			id = id,
			name = k,
			audioGroup = "Enemies",
			parent = self.Model.PrimaryPart,
			volume = 0.5,
			looped = k == "Drive" or string.match(k, "Loop$")
		})

		self.sounds[k] = v2
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			warn("changing state", p)
			self.stateManager:changeState(p, self, ...)
		end,
		StunEffect = function()
			self.sounds.CancelStunLoop:Play()
			self.sounds.Explosion:Play()

			EmitterManager.Emit("ShockDuckyExplosion", CFrame.new(self.Model.PrimaryPart.Position), 25)
		end,
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end,
		MegaSpawn = function(position)
			local clone = nerdDuck.DuckyDecoySpawn:Clone()
			clone.Parent = workspace
			clone.Position = position
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 5)
		end,
		SpawnEffect = function(position)
			local clone = nerdDuck.SpawnVFX:Clone()
			clone.Parent = workspace
			clone.Position = position
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 5)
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