local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Animator = {}
Animator.__index = Animator

local function emitParticles(spawnEffect)
	for _, emitter in ipairs(spawnEffect:GetChildren()) do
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

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "Summoning",
			onEnter = function()
				self._animations.Summon:Play()
				TimescaleUtilities.Wait(0.8)
				emitParticles(self.Model.HumanoidRootPart.SpawnEffect)
			end
		},
		{
			name = "Attacking",
			onEnter = function(p)
				self._animations.SpellThrow:Play()
				self:_face(p)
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
		StateChanged = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		Projectile = function(data)
			local part = Instance.new("Part")
			part.Size = Vector3.new(0.5, 0.5, 0.5)
			part.Anchored = true
			part.CanCollide = false
			part.Color = Color3.fromRGB(255, 0, 0)
			part.Transparency = 0.5
			part.Parent = workspace.Trash

			ItemDrop.Drop(
				data.start,
				data.goal,
				part,
				data.dtMultiplier,
				data.gravity,
				data.velocity,
				function(_, p, p2)
					return CFrame.lookAt(p2, p).Rotation
				end
			):andThen(function()
				part:Destroy()

				local part2 = Instance.new("Part")
				part2.Size = Vector3.new(data.radius * 2, data.radius * 2, data.radius * 2)
				part2.Anchored = true
				part2.CanCollide = false
				part2.Color = Color3.fromRGB(255, 0, 0)
				part2.Transparency = 0.9
				part2.Position = data.goal
				part2.Shape = Enum.PartType.Ball
				part2.Parent = workspace.Trash

				TimescaleUtilities.CleanUp(part2, data.duration)
			end)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator