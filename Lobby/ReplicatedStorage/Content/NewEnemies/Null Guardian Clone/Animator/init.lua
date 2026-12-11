local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local NullGuardian = ReplicatedStorage.Assets.Effects.Mob.NullGuardian

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model.Animations

	self.stateManager = StateManager.new()

	local NullGuardianAnimatorStates = require(script:WaitForChild("NullGuardianAnimatorStates"))
	self.stateManager:addStates(NullGuardianAnimatorStates)

	self.animations = {}

	for _, child in animations:GetChildren() do
		local v = Animation.new({
			Track = child,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			warn("changing state", p)
			self.stateManager:changeState(p, self, ...)
		end,
		PathChange = function(pathName, pathDistance)
			self.PathName = pathName
			self.PathDistance = pathDistance

			self:RefreshPath(nil, nil, true)
		end,
		NullAura = function()
			if not self.Model:FindFirstChild("NullAura") then
				local clone = NullGuardian.NullAura:Clone()
				clone:PivotTo(self.Model.PrimaryPart.CFrame)
				local motor6D = Instance.new("Motor6D")
				motor6D.Part0 = self.Model.PrimaryPart
				motor6D.Part1 = clone.PrimaryPart
				motor6D.C0 = CFrame.Angles(0, 1.5707963267948966, 0)
				motor6D.Parent = clone.PrimaryPart
				clone.Parent = self.Model
				EmitterManager.toggle(clone, true)
				EasySound.Play({
					id = 137467692142513,
					audioGroup = "Enemies",
					parent = clone.PrimaryPart,
					volume = 0.5,
					looped = true
				})
			end
		end
	}

	self.Executables.ChangeState("Walk")
end

return Animator