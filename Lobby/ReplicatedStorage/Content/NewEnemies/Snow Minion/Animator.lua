local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)

local Animator = {}
Animator.__index = Animator

function Animator:_face(p)
	local humanoidRootPart = self.Model.HumanoidRootPart
	local position = humanoidRootPart.Position

	humanoidRootPart.CFrame = CFrame.new(position, (Vector3.new(p.X, position.Y, p.Z)))
end

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	self._stateManager:addStates({
		{
			name = "Throw",
			onEnter = function()
				self._animations.Throw:Play()
			end
		},
		{
			name = "ThrowWind",
			onEnter = function()
				self.Model.Handle.Transparency = 0
				self._animations.Windup:Play()

				local length = self._animations.Windup.Length

				if length then
					local v = length / self.Stats.WindUpTime
					self._animations.Windup:AdjustSpeed(v)
				end
			end
		},
		{ name = "Walking" }
	})

	self.Executables = {
		StateChanged = function(p: string)
			self._stateManager:changeState(p)
		end,
		Projectile = function(state)
			self.Model.Handle.Transparency = 1
			state.endPosition += Vector3.new(math.random(), 0, math.random())

			self:_face(state.endPosition)

			local clone = self.Model.Handle:Clone()
			clone.Transparency = 0
			clone.Anchored = true

			ItemDrop.Drop(
				state.startPosition,
				state.endPosition,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(_, p, p2)
					return CFrame.new(p2, p).Rotation
				end
			):andThen(function()
				EmitterManager.Emit("SnowballHit", CFrame.new(state.endPosition), 2)
				clone:Destroy()
			end)

			clone.Parent = workspace
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator