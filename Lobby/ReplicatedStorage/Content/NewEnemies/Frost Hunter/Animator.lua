local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Cooldown = require(ReplicatedStorage.Client.Modules.Cooldown)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local Animator = {}
Animator.__index = Animator

function Animator:_face(p, vector3: Vector3)
	local position = self.Model.PrimaryPart.Position
	local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

	self.Model.PrimaryPart.CFrame = self.Model.PrimaryPart.CFrame:Lerp(cframe, p * 4)
end

function Animator:_setAnimations()
	self._currentAnimations = {}

	for _, animation in self.Model.Animations:GetChildren() do
		if animation:IsA("Animation") and animation.Name ~= "Walk" then
			self._currentAnimations[animation.Name] = Animation.new({
				Track = animation,
				Target = self.Model.AnimationController.Animator,
				IgnorePriority = true,
				IsPersistent = true,
				Preload = true
			})
		end
	end
end

function Animator:_playAnimation(p: string, ...)
	if self._currentAnimations[p] then
		self._currentAnimations[p]:Play(...)
	end
end

function Animator:Initialize()
	self._stateManager = StateManager.new()
	self._cooldown = Cooldown.new(0)
	self._currentTarget = nil
	self:_setAnimations()

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				for _, currentAnimation in pairs(self._currentAnimations) do
					currentAnimation:Stop(0)
				end
			end
		},
		{
			name = "ThrowStart",
			onEnter = function(currentTarget)
				self._currentTarget = currentTarget
				self:_playAnimation("ThrowIntro", 0)
				self:_playAnimation("ThrowIdle")
			end,
			onUpdate = function(p)
				if not self._currentTarget then
					return
				end

				local primaryPart = self._currentTarget.PrimaryPart

				if not primaryPart then
					return
				end

				self:_face(p, primaryPart.Position)
			end
		},
		{
			name = "Throw",
			onEnter = function(instance)
				if not (instance and instance.PrimaryPart) then
					return
				end

				self:_playAnimation("Throw", 0)

				local v = {
					startPosition = self.Model.Spear.Position,
					endPosition = instance.PrimaryPart.Position - Vector3.new(0, instance:GetExtentsSize().Y / 2, 0)
				}

				for k, v2 in self.Stats.ProjectileData do
					v[k] = v2
				end

				local clone = self.Model.Spear:Clone()
				clone.Transparency = 0
				clone.Anchored = true

				ItemDrop.Drop(
					v.startPosition,
					v.endPosition,
					clone,
					v.dtMultiplier,
					v.gravity,
					v.velocity,
					function(_, p, p2)
						return CFrame.new(p2, p).Rotation
					end
				):andThen(function()
					clone:Destroy()
				end)

				clone.Parent = workspace
			end
		}
	})

	self._stateManager:changeState("Walking")

	self.Executables = {
		ChangeState = function(p, ...)
			self._stateManager:changeState(p, ...)
		end,
		Death = function()
			self:_playAnimation("Death")
		end
	}

	self:BindToStep("StateUpdate", function(p)
		self._stateManager:step(p)
	end)

	self.Maid:Mark(self._stateManager)
end

return Animator