local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Sounds = require(script.Parent.Sounds)

local Referee = ReplicatedStorage.Assets.Effects.Mob.Referee

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animator = self.Model.AnimationController.Animator

	local v = Animation.new({
		Track = self.Model.Animations.Attack,
		Target = animator,
		IgnorePriority = true,
		IsPersistent = true,
		Preload = true
	})

	for k, v2 in {
		Start = function()
			self._effect = Referee.FireEffect:Clone()
			self._effect.Parent = workspace.Trash
			self.Maid:Mark(self._effect)
			EmitterManager.toggle(self._effect, true)
			self._setConnection = RunService.Heartbeat:Connect(function(_)
				if self._effect then
					local worldCFrame = self.Model.Fire.Value.WorldCFrame
					self._effect.CFrame = CFrame.lookAlong(
						worldCFrame.Position,
						worldCFrame.LookVector * Vector3.new(1, 0, 1)
					)
				end
			end)
			self.Maid:Mark(self._setConnection)

			TimescaleUtilities.Delay(10, function()
				if self._effect then
					self._effect:Destroy()
					self._effect = nil

					if self._setConnection then
						self._setConnection:Disconnect()
						self._setConnection = nil
					end
				end
			end)
		end,
		End = function()
			if self._setConnection then
				self._setConnection:Disconnect()
				self._setConnection = nil
			end

			if self._effect then
				EmitterManager.toggle(self._effect, false)
			end

			TimescaleUtilities.Delay(5, function()
				if self._effect then
					self._effect:Destroy()
					self._effect = nil
				end
			end)
		end
	} do
		v.Controller:GetMarkerReachedSignal(k):Connect(v2)
	end

	self.Executables = {
		BurnEffect = function(instance)
			local clone = Referee.Burn:Clone()
			clone.Parent = workspace.Trash
			clone:PivotTo(instance.PrimaryPart.CFrame)
			clone.Size = instance:GetExtentsSize()

			local weldConstraint = Instance.new("WeldConstraint")
			weldConstraint.Part0 = clone
			weldConstraint.Part1 = instance.PrimaryPart
			weldConstraint.Parent = clone

			TimescaleUtilities.Delay(3, function()
				for _, effect in clone:GetDescendants() do
					if not (effect:IsA("ParticleEmitter") or effect:IsA("Beam") or effect:IsA("Trail")) then
						continue
					end

					effect.Enabled = false
				end

				TimescaleUtilities.Delay(2, function()
					clone:Destroy()
				end)
			end)
		end,
		Fire = function(p)
			self:Face(p, TweenInfo.new(0.5))
			v:Play()

			EasySound.Play({
				id = Sounds.WhistleSounds[math.random(1, #Sounds.WhistleSounds)],
				volume = 0.5,
				soundGroupName = "Enemies",
				position = self.Position,
				parent = workspace.CurrentCamera
			})

			local guid = HttpService:GenerateGUID(false)

			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = self.Stats.FireRange,
				initialAngle = 0,
				desiredAngle = self.Stats.Angle,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = CFrame.new(
					self.Model.PrimaryPart.Node.WorldPosition * Vector3.new(1, 0, 1),
					p * Vector3.new(1, 0, 1)
				) * CFrame.new(0, self.Model.PrimaryPart.Node.WorldPosition.Y + 0.1, 0),
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = 2
			})

			TimescaleUtilities.Wait(3)

			AreaIndicatorStore.remove(guid)
		end
	}
end

return Animator