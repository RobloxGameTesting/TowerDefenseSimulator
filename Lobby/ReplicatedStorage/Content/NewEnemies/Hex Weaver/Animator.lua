local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function emitParticles(instance)
	for _, emitter in ipairs(instance:GetChildren()) do
		if not emitter:IsA("ParticleEmitter") then
			continue
		end

		local emitCount = emitter:GetAttribute("EmitCount")

		if emitCount then
			emitter:Emit(emitCount)
		end
	end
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

	self._particles = {}

	for _, emitter in ipairs(self.Model:WaitForChild("Handle"):GetDescendants()) do
		if emitter:IsA("ParticleEmitter") then
			table.insert(self._particles, emitter)
		end
	end

	self._effects = {
		HideBox = function()
			self.Model.Handle.Transparency = 1

			for _, particle in ipairs(self._particles) do
				particle:Clear()
				particle.Enabled = false
			end
		end,
		ShowBox = function()
			self.Model.Handle.Transparency = 0.1

			for _, particle in ipairs(self._particles) do
				particle.Enabled = true
			end
		end
	}

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{
				CFrame = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
			}
		):Play()
	end

	function self:_trackAnimationEvents(object)
		local connection = object:GetMarkerReachedSignal("Effect"):Connect(function(p: string)
			local effect = self._effects[p]

			if effect then
				effect()
			end
		end)
		object.Ended:Connect(function()
			connection:Disconnect()
		end)
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "ThrowBox",
			onEnter = function(vector3: Vector3)
				self:_trackAnimationEvents((self._animations.Throw:Play()))
				self:_face(vector3)
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
			end
		}
	})

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		Projectile = function(state)
			local clone = self.Model.Handle:Clone()
			clone.Parent = workspace.Trash
			clone.Anchored = true
			clone.BallTop.Glow.Enabled = true
			clone.Transparency = 0.1

			state.start = self.Model.Handle.Position

			ItemDrop.Drop(
				state.start,
				state.goal,
				clone,
				state.dtMultiplier,
				state.gravity,
				state.velocity,
				function(_, _, _) end
			):andThen(function()
				clone:Destroy()
			end)
		end,
		Explosion = function(vector3: Vector3, _: number)
			EmitterManager.Emit("CrystalBallExplosion", CFrame.new(vector3 + Vector3.new(0, 1, 0)))
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator