local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local DialogController = require(ReplicatedStorage.Client.Controllers.Shared.DialogController)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

function Animator:Initialize()
	self.Name = "Executioner"

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart
		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	function self.Intro()
		print("Running intro")

		for _, v in pairs({
			{
				Speaker = "Executioner",
				Emotion = "Neutral",
				Text = "Umbra, get ready to be EXECUTED!"
			},
			{
				Speaker = "Executioner",
				Emotion = "Neutral",
				Text = "I'm gonna chop you all to bits!"
			}
		}) do
			DialogController.Queue(v)
		end
	end

	self.Executables = {
		Attack = function(p, duration, p2, p3)
			Animation.new({
				Track = self.Model.Animations.Throw,
				Target = self.Model.AnimationController
			}):Play()

			local cframe = self.Model.HumanoidRootPart.CFrame
			local face = self.Face(p)

			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = face }
			):Play()

			self:Delay(duration)
			self.Model.Head.Throw:Play()

			self:Delay(p2)

			local v = (p3 - p2 - duration) * 0.9
			TweenService:Create(
				self.Model.HumanoidRootPart,
				TweenInfo.new(v, Enum.EasingStyle.Sine, Enum.EasingDirection.In, 0, false, 0),
				{ CFrame = cframe }
			):Play()
		end,
		Hit = function()
			local handle = self.Model:FindFirstChild("Handle")

			if handle then
				local hitSound = handle:FindFirstChild("Hit") and handle.Hit:Clone()
				hitSound.Name = "HitSound"
				hitSound.Parent = handle
				hitSound.PlaybackSpeed = Random.new():NextNumber(
					hitSound.PlaybackSpeed * 0.9,
					hitSound.PlaybackSpeed * 1.2
				)
				hitSound:Play()

				TimescaleUtilities.Delay(hitSound.TimeLength, function()
					hitSound:Destroy()
				end)

				for _, emitter in pairs(handle.Effect:GetChildren()) do
					if not emitter:IsA("ParticleEmitter") then
						continue
					end

					local emitCount = emitter:GetAttribute("EmitCount")

					if emitCount then
						emitter:Emit(emitCount)
					end
				end

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
			end
		end,
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					self:Delay(0.001)
				end

				self:Delay(v.Controller.Length * 0.95)
				v.Controller:AdjustSpeed(0)
			end)
		end
	}

	if GameState == "Act1" then
		self.Intro()
	end
end

return Animator