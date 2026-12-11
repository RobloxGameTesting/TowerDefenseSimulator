local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local fallenBlood = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("FallenBlood")
local poisonBubble = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob"):WaitForChild("PoisonBubble")

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}
	self._animations.Walk = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Walk")
	})

	self._animations.Spit = Animation.new({
		Target = animationController,
		Track = animations:WaitForChild("Spit"),
		ShouldStopAtEnd = true,
		IgnorePriority = true
	})

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

		self.Model:PivotTo(cframe)
	end

	function self:_fireProjectile(state)
		local clone = poisonBubble:Clone()
		clone.Parent = workspace.Trash

		state.start = self.Model.PrimaryPart.Torso.Head.Start.WorldPosition

		local lifeTime = ItemDrop.GetTimeToDestinationWithGV(state.start, state.goal, state.gravity, state.velocity) / state.dtMultiplier

		local guid = HttpService:GenerateGUID(false)
		AreaIndicatorStore.create(guid, {
			type = "full",
			radius = state.radius,
			tweenInfo = TweenInfo.new(lifeTime),
			lifeTime = lifeTime,
			color3 = Color3.fromRGB(255, 0, 64),
			position = state.goal,
			fadeInTime = 0.25
		})

		ItemDrop.Drop(
			state.start,
			state.goal,
			clone.Bubble,
			state.dtMultiplier,
			state.gravity,
			state.velocity,
			function(_, _, _) end
		):andThen(function()
			clone.Bubble.Transparency = 1

			for _, emitter in pairs(clone.Bubble.Core:GetChildren()) do
				if emitter:IsA("ParticleEmitter") then
					emitter.Enabled = false
				end
			end

			TimescaleUtilities.CleanUp(clone, 2)

			EmitterManager.Emit("BlightWalkerExplosion", CFrame.new(state.goal))

			TimescaleUtilities.Wait(1)
			AreaIndicatorStore.remove(guid)
		end)
	end

	self._stateManager:addStates({
		{
			name = "Walk",
			onEnter = function()
				self._animations.Walk:Play()
			end,
			onLeave = function()
				self._animations.Walk:Stop()
			end
		},
		{
			name = "Spit",
			onEnter = function(p)
				self._animations.Spit:Play()
				self:_face(p.goal)
				self:_fireProjectile(p)
			end,
			onLeave = function()
				self._animations.Spit:Stop()
			end
		}
	})

	self.Executables = {
		CreatePuddle = function(vector3: Vector3, p: number)
			local clone = fallenBlood[math.random(1, #fallenBlood:GetChildren())]:Clone()

			clone.CFrame = CFrame.new(vector3 + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, math.rad((math.random(0, 360))), 0)

			clone.Parent = workspace.Terrain

			local size = clone.Size
			clone.Size = Vector3.new(0, 0, 0)
			TweenService:Create(clone, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Size = size
			}):Play()

			TimescaleUtilities.Delay(p, function()
				local tween = TweenService:Create(clone, TweenInfo.new(1), {
					Size = size * 0.5,
					Transparency = 1
				})

				tween:Play()
				tween.Completed:Connect(function()
					clone:Destroy()
				end)
			end)
		end,
		Projectile = function(p)
			self._stateManager:changeState("Spit", p)
			self:_fireProjectile(p)
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end
	}

	self._stateManager:changeState("Walk")
end

return Animator