local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local fallenBlood = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Misc"):WaitForChild("FallenBlood")

local Animator = {}
Animator.__index = Animator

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
		EnableTrail = function()
			self.Model["Left Chainspike"].Trail.Enabled = true
			self.Model["Right Chainspike"].Trail.Enabled = true
		end,
		DisableTrail = function()
			self.Model["Left Chainspike"].Trail.Enabled = false
			self.Model["Right Chainspike"].Trail.Enabled = false
		end,
		Step = function()
			Shaker:Shake({ 0.25, 5, 0, 1.5 }, 0.5, 1, {
				position = self.Model.PrimaryPart.Position,
				radius = 100
			})

			local step = self.Model.HumanoidRootPart.Step
			EasySound.Play({
				id = step.SoundId,
				volume = 1,
				playbackSpeed = step.PlaybackSpeed + math.pow(-1, (math.random(0, 1))) * math.random(0, 10) / 100,
				position = self.Model.HumanoidRootPart.Position,
				soundGroupName = "Enemies"
			})
		end,
		Puddle = function(vector3: Vector3, p: number)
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
		end
	}

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		local cframe = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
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
				self:_trackAnimationEvents((self._animations.Walk:Play()))
				self.Model.HumanoidRootPart.ChainballDrag:Play()
				self.Model["Right Chainspike"].DirtParticles.Dirt.Enabled = true
				self.Model["Right Chainspike"].DirtParticles.Dust.Enabled = true
				self.Model["Left Chainspike"].DirtParticles.Dirt.Enabled = true
				self.Model["Left Chainspike"].DirtParticles.Dust.Enabled = true
			end,
			onLeave = function()
				self.Model.HumanoidRootPart.ChainballDrag:Stop()
				self.Model["Right Chainspike"].DirtParticles.Dirt.Enabled = false
				self.Model["Right Chainspike"].DirtParticles.Dust.Enabled = false
				self.Model["Left Chainspike"].DirtParticles.Dirt.Enabled = false
				self.Model["Left Chainspike"].DirtParticles.Dust.Enabled = false
			end
		},
		{
			name = "Attack",
			onEnter = function(position, p)
				local face = self:_face(position)
				self.Rotation = CFrame.new() * face.Rotation
				self:_trackAnimationEvents((self._animations.Attack:Play()))
				self.Model.HumanoidRootPart.Anticipation:Play()
				TimescaleUtilities.Wait(1)
				EffectsController.GroundSmash(CFrame.new(position), p)
				Shaker:Shake({ 1.5, 10, 0, 1.5 }, 0.5, 1, { position = position, radius = 100 })

				EmitterManager.Emit("GroundImpact", CFrame.new(position), p)

				local attachment = Instance.new("Attachment")
				attachment.Parent = workspace.Terrain
				attachment.Position = position
				EasySound.Play({ id = 18430359458, parent = attachment, soundGroupName = "Enemies" })
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
				self.Model.HumanoidRootPart.Death:Play()
			end
		}
	})

	self.Executables = {
		AreaIndicator = function(radius: number, position: CFrame, duration: number)
			local guid = HttpService:GenerateGUID(false)

			AreaIndicatorStore.create(guid, {
				type = "full",
				radius = radius,
				color3 = Color3.fromRGB(255, 0, 64),
				position = position,
				tweenInfo = TweenInfo.new(duration),
				lifeTime = duration,
				fadeInTime = 0.5
			})

			TimescaleUtilities.Wait(duration + 0.25)

			AreaIndicatorStore.remove(guid)
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		Effect = function(p: string, ...)
			local effect = self._effects[p]

			if effect then
				effect(...)
			end
		end,
		CreatePuddle = function(vector3: Vector3, p: number)
			self._effects.Puddle(vector3, p)
		end
	}

	self._stateManager:changeState("Walking")
end

return Animator