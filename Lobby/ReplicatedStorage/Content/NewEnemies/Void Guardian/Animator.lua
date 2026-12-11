local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local VoidGuardian = ReplicatedStorage.Assets.Effects.Mob.VoidGuardian

local Animator = {}
Animator.__index = Animator

function Animator:_playAnimation(p: string, p2)
	local animation = self._animations[p]

	if not animation then
		return
	end

	animation:Play(p2)
end

function Animator:_stopAnimation(p: string)
	local animation = self._animations[p]

	if not animation then
		return
	end

	animation:Stop()
end

function Animator:Initialize()
	self._animations = {}
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	local create = Create("Sound", {
		Name = "SummonPortal",
		SoundId = "rbxassetid://117524871823841",
		Volume = 0.75,
		Parent = self.Model.PrimaryPart
	})

	create.SoundGroup = SoundService.Enemies

	for _, child in animations:GetChildren(), nil, nil do
		if child.Name == "Walk" then
			continue
		end

		local v = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = true,
			Preload = true
		})

		self._animations[child.Name] = v
	end

	self.Executables = {
		Death = function()
			self:_stopAnimation("Attack")
			self:_playAnimation("Death", 0)
		end,
		Attack = function(vector3: Vector3)
			self:_playAnimation("Attack")
			local face = self:Face(vector3, TweenInfo.new(0.65), true)
			self:CreateAreaIndicator({
				angle = self.Stats.FOV,
				radius = self.Stats.AttackRadius,
				openTime = 0.65,
				cframe = face * CFrame.new(0, self.Model.PrimaryPart.Node.Position.Y, 0)
			})

			create:Play()
			self:Delay(0.45, function()
				local clone = VoidGuardian.Attack:Clone()
				clone.CFrame = self.Model.PrimaryPart.CFrame * CFrame.new(0, 0, -5)
				clone.Parent = workspace
				EmitterManager.manualEmit(clone)
				TimescaleUtilities.CleanUp(clone, 3)
			end)
		end
	}
end

return Animator