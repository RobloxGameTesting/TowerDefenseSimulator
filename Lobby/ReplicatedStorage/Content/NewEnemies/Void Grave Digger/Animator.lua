local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local LightningBolt = require(ReplicatedStorage.Shared.Modules.Lightning.LightningBolt)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}

Animator.__index = Animator

local graveDigger = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Mob"):WaitForChild("GraveDigger")

function Animator:Initialize()
	self._dead = false

	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")
	local handle = self.Model:WaitForChild("Handle")
	local random = Random.new()

	local v = {
		WorldPosition = self.Model.HumanoidRootPart.Position + Vector3.new(0, 30, 0),
		WorldAxis = Vector3.new(0, 0, 1)
	}

	self._stateManager = StateManager.new()
	self._animations = {}
	self._beams = {}

	for _, child in ipairs(animations:GetChildren()) do
		self._animations[child.Name] = Animation.new({
			Track = child,
			Target = animationController,
			Preload = true
		})
	end

	function self._lightningEffect(flag: boolean, vector3: Vector3?)
		v.WorldPosition = vector3 or self.Model.HumanoidRootPart.Position + Vector3.new(0, 30, 0)

		if flag then
			for _, beam in ipairs(self._beams) do
				beam:Destroy()
			end

			table.clear(self._beams)

			local v2 = LightningBolt.new(v, handle.Attachment, 14)
			v2.Thickness = 0.25
			v2.Color = Color3.fromRGB(223, 154, 240)
			v2.MaxRadius = 1
			v2.PulseSpeed = 20
			v2.Frequency = 2
			v2.AnimationSpeed = 20

			table.insert(self._beams, v2)
		else
			for _, beam in ipairs(self._beams) do
				beam:DestroyDissipate()
			end

			table.clear(self._beams)
		end
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				self._animations.Walk:Play()
			end
		},
		{
			name = "Summon",
			onEnter = function()
				local v2 = self._animations.GraveIntro:Play()

				TimescaleUtilities.Wait(v2.Length * 0.85)

				Shaker:Shake({ 5, 10, 0, 1.5 }, 0.5, 1, {
					position = self.Model.PrimaryPart.Position,
					radius = 100
				})

				if self._stateManager.currentState.name == "Summon" then
					self._lightningEffect(true)
					self._animations.GraveLoop:Play()
				end
			end,
			onLeave = function()
				self._lightningEffect(false)
			end
		},
		{
			name = "Stomp",
			onEnter = function(p)
				self._animations.Stomp:Play()

				TimescaleUtilities.Wait(0.8)

				if self._stateManager.currentState.name == "Stomp" then
					local worldPosition = self.Model.HumanoidRootPart.Node.WorldPosition
					EffectsController.GroundSmash(CFrame.new(worldPosition), p)
					EmitterManager.Emit("VoidGraverSmash", CFrame.new(worldPosition), p)

					Shaker:Shake({ 5, 10, 0, 1.5 }, 0.5, 1, {
						position = worldPosition,
						radius = p * 8
					})
				end
			end
		},
		{
			name = "Shovel",
			onEnter = function(p, list, p2)
				local v2 = workspace:GetServerTimeNow() - p2
				self._animations.Dig:Play()

				self:_face(p)
				TimescaleUtilities.Wait(1.35 - v2)

				if self._stateManager.currentState.name == "Shovel" and #list > 0 then
					for _, item in pairs(list) do
						self:_throwRock(item.Position, item.Velocity)
					end
				end
			end
		},
		{
			name = "Death",
			onEnter = function()
				self._animations.Death:Play()
			end
		}
	})

	function self:_throwRock(position: Vector3, p: number)
		local number = random:NextNumber()
		local clone = graveDigger:WaitForChild("DirtBlockVoid"):Clone()
		local number2 = random:NextNumber(1.5, 2.5)
		clone.Transparency = 0
		clone.Size = Vector3.new(0, 0, 0)

		for _, trail in ipairs(clone:GetDescendants()) do
			if trail:IsA("Trail") then
				trail.Enabled = true
			end
		end

		clone.Parent = workspace.CurrentCamera

		TweenService:Create(clone, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.new(number2, number2, number2)
		}):Play()

		TweenService:Create(clone.SurfaceAppearance, TweenInfo.new(0.1), { EmissiveStrength = 5 }):Play()

		TimescaleUtilities.Delay(0.15, function()
			TweenService:Create(
				clone.SurfaceAppearance,
				TweenInfo.new(3, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
				{ EmissiveStrength = 0.2 }
			):Play()
		end)

		coroutine.wrap(function()
			ItemDrop.Drop(handle.Attachment.WorldPosition, position, clone, 8, -0.7, p, function(p2, p3, p4)
				CFrame.new()
				local v2 = CFrame.lookAt(p3, p4) * CFrame.Angles(number + p2, number + p2, 0)
				return v2 - v2.Position
			end):andThen(function(_)
				EmitterManager.Emit("VoidExplosion", CFrame.new(clone.Position), 5)
				local number3 = random:NextNumber(1, 3)
				Shaker:Shake({ 3, 5, 0, 1.5 }, 0.5, 1, { position = position, radius = 30 })

				for _, emitter in pairs(clone.Attachment:GetChildren()) do
					if emitter:IsA("ParticleEmitter") then
						emitter:Emit(emitter:GetAttribute("EmitCount") or 8)
					end
				end

				TimescaleUtilities.Wait(number3)

				TweenService:Create(clone, TweenInfo.new(1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					Size = Vector3.new(0, 0, 0)
				}):Play()

				TimescaleUtilities.Wait(1)

				clone:Destroy()
			end)
		end)()
	end

	function self:_face(vector3: Vector3)
		local position = self.Model.PrimaryPart.Position
		TweenService:Create(
			self.Model.PrimaryPart,
			TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut),
			{
				CFrame = CFrame.new(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))
			}
		):Play()
	end

	self.Executables = {
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, ...)
		end,
		SummonOutro = function()
			if self._stateManager.currentState.name == "Summon" then
				self._animations.GraveOutro:Play()
				self._animations.GraveLoop:Stop()
				self._animations.GraveIntro:Stop()

				self._lightningEffect(false)
			end
		end
	}
end

return Animator