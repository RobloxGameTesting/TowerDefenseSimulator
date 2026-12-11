local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local v = {
	Stomp = { Volume = 0.5 }
}

local v2 = {
	Shoot = 93704949210035,
	SummonAPCs = 137078319439767,
	CallToWar = 74891254412445,
	Death = 118799382693649,
	Stomp = 17284713381
}

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self.stateManager = StateManager.new()

	self.animations = {}
	self.sounds = {}

	for k, id in v2 do
		local v3 = EasySound.Create({
			id = id,
			name = k,
			audioGroup = "Enemies",
			parent = self.Model.PrimaryPart,
			volume = 2.8,
			looped = k == "Walk" or string.match(k, "Loop$")
		})

		if v[k] then
			for k2, v4 in v[k] do
				v3[k2] = v4
			end
		end

		self.sounds[k] = v3
	end

	for _, child in animations:GetChildren(), nil, nil do
		local v3 = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v3
	end

	task.defer(function()
		self.WalkTrack:GetMarkerReachedSignal("Thump"):Connect(function()
			self:CameraShakeFromEnemy(2)
			self.sounds.Stomp:Play()
		end)
	end)

	self.Maid:Mark(self.stateManager)

	self.Executables = {
		ChangeState = function(p: string, ...)
			self.stateManager:changeState(p, self, ...)
		end
	}

	local CorruptedCommanderAnimatorStates = require(script:WaitForChild("CorruptedCommanderAnimatorStates"))
	self.stateManager:addStates(CorruptedCommanderAnimatorStates)
	self.stateManager:changeState("Walk", self)
end

function Animator.animate(p, p2: string, value: number?)
	local animation = p.animations[p2]

	if animation then
		animation:Play(value or 0.2, 1, 1)
	end

	return animation.Controller
end

function Animator.playSound(p, p2: string)
	local sound = p.sounds[p2]

	if sound then
		sound:Play()
	end
end

function Animator:CameraShakeFromEnemy(p: number)
	Shaker:Shake({ p, 10, 0.1, 1 }, 0.1, 0.25, {
		position = self.Model.PrimaryPart.Position,
		radius = 30
	})
end

return Animator