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

	self._effects = {
		HideBox = function()
			self.Model.Handle.Transparency = 1
			self.Model.Handle.Lid.Transparency = 1
		end,
		ShowBox = function()
			self.Model.Handle.Transparency = 0
			self.Model.Handle.Lid.Transparency = 0
		end
	}

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
			{ CFrame = cframe }
		):Play()

		return cframe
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
				local face = self:_face(vector3)
				self.Rotation = CFrame.new() * face.Rotation

				self:_trackAnimationEvents((self._animations.Throw:Play()))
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
		Projectile = function(data)
			local clone = self.Model.Handle:Clone()
			clone.Parent = workspace.Trash
			clone.Transparency = 0
			clone.Lid.Transparency = 0
			clone.Anchored = true
			clone.CanCollide = false

			ItemDrop.Drop(
				data.start,
				data.goal,
				clone,
				data.dtMultiplier,
				data.gravity,
				data.velocity,
				function(p, p2, p3)
					return (CFrame.lookAt(p2, p3) * CFrame.Angles(p, 0, 0)).Rotation
				end
			):andThen(function()
				clone:Destroy()
			end)
		end,
		Explosion = function(position: Vector3, p: number)
			EmitterManager.Emit("ConfuseExplosion", CFrame.new(position), p)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator