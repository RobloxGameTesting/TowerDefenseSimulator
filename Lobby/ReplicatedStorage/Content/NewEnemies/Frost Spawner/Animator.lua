local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local v = { "Walk" }

function Animator:_tweenBeamTransparency(p: number)
	TweenService:Create(self._beamTransparency, TweenInfo.new(1), { Value = p }):Play()
end

function Animator:_playSound(childName: string)
	local child = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if child then
		child:Play()
	else
		warn(`sound {childName} not found!`)
	end
end

function Animator:_stopSound(childName: string)
	local child = self.Model.HumanoidRootPart:FindFirstChild(childName)

	if child and child.IsPlaying then
		child:Stop()
	else
		warn(`sound {childName} not found!`)
	end
end

function Animator:_playAnimation(p: string, ...)
	for _, animation in self.Animations do
		animation:Stop()
	end

	local animationCallback = self._animationCallbacks[p]

	if animationCallback and animationCallback.Start then
		animationCallback.Start()
	end

	self.Animations[p]:Play(...)
end

function Animator._emit(_, instance)
	for _, child in instance:GetChildren() do
		child:Emit(child:GetAttribute("EmitCount"))
	end
end

function Animator:_setupAnimations()
	self.Animations = {}

	for _, animation in self.Model.Animations:GetChildren() do
		if not animation:IsA("Animation") or table.find(v, animation.Name) then
			continue
		end

		self.Animations[animation.Name] = Animation.new({
			Track = animation,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			IsPersistent = true,
			Preload = true,
			Callback = function()
				if not self._animationCallbacks[animation.Name] then
					return
				end

				local animationCallback = self._animationCallbacks[animation.Name]

				if animationCallback.End then
					animationCallback.End()
				end
			end
		})
	end
end

function Animator:Initialize()
	self:_setupAnimations()
	self:_playSound("Drive")

	self._beamTransparency = Instance.new("NumberValue")
	self._beamTransparency.Name = "BeamTransparency"
	self._beamTransparency.Value = 0

	self:BindToStep("BeamTransparency", function()
		for _, child in self.Model.SpaceRoot:GetChildren() do
			if child:FindFirstChild("Beam") then
				child.Beam.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.116, 1),
					NumberSequenceKeypoint.new(0.356, self._beamTransparency.Value),
					NumberSequenceKeypoint.new(1, 1)
				})
			end
		end
	end)

	self._animationCallbacks = {}
	self.Executables = {
		Driving = function()
			self:_tweenBeamTransparency(0.438)

			for _, emitter in self.Model.SpaceRoot:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = true
				end
			end

			self:_playAnimation("Close")
			self:_playSound("Drive")
			self:_playSound("Close")
		end,
		Stopped = function()
			self:_tweenBeamTransparency(1)

			for _, emitter in self.Model.SpaceRoot:GetDescendants() do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			self:_stopSound("Drive")
			self.Animations.Open:AdjustSpeed(1)
			self:_playAnimation("Open")
			self:_playSound("Open")
			self:Wait(2 / 3)
			self.Animations.Open:Pause()
		end
	}
end

return Animator