local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animator = {}
Animator.__index = Animator

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

function Animator:Initialize()
	self.barrageState = false
	self.targetPosition = Vector3.new(0, 0, 0)
	self.laserStarted = workspace:GetServerTimeNow()
	self.dead = false

	local cannons = self.Model:WaitForChild("Cannons")

	self.laserAnimation = Animation.new({
		Track = self.Model.Animations.Laser,
		Target = self.Model.AnimationController
	})

	function self.Face(p)
		local humanoidRootPart = self.Model.HumanoidRootPart

		return CFrame.new(humanoidRootPart.CFrame.Position, (Vector3.new(p.X, humanoidRootPart.Position.Y, p.Z)))
	end

	self.Executables = {
		Barrage = function(p, targetPosition, laserStarted, p2)
			local humanoidRootPart = self.Model.HumanoidRootPart

			if p then
				self.targetPosition = targetPosition
				self.laserStarted = laserStarted

				local face = self.Face(targetPosition)
				TweenService:Create(
					self.Model.HumanoidRootPart,
					TweenInfo.new(1, Enum.EasingStyle.Cubic, Enum.EasingDirection.In, 0, false, 0),
					{ CFrame = face }
				):Play()
				self.laserAnimation:Play()
				self.Model.Head.Laser:Play()

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, p2, 0.5)
			else
				self.laserAnimation:Stop()
				self.Model.Head.Laser:Stop()
			end

			self.barrageState = p

			for i = 1, self.ControllerStats.laserCount do
				local child = cannons:FindFirstChild("Cannon" .. i)
				local child2 = humanoidRootPart:FindFirstChild("BeamEnd" .. i)

				if not (child and child2) then
					continue
				end

				for _, effect in pairs(child2:GetChildren()) do
					if effect:IsA("ParticleEmitter") or effect:IsA("Beam") then
						effect.Enabled = p
					end
				end
			end
		end,
		Summon = function()
			Animation.new({
				Track = self.Model.Animations.Summon,
				Target = self.Model.AnimationController
			}):Play()
			self.Model.Head.Taunt:Play()
			Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)
		end,
		Death = function()
			local v = Animation.new({
				Track = self.Model.Animations.Death,
				Target = self.Model.AnimationController
			})

			v:Play()

			self.Model.Head.Died:Play()

			task.defer(function()
				while v.Controller.Length == 0 do
					task.wait()
				end

				task.wait(v.Controller.Length * 0.98)
				v.Controller:AdjustSpeed(0)
			end)

			for _ = 1, 6 do
				local vector3 = Vector3.new(
					Random.new():NextNumber(-4, 4),
					Random.new():NextNumber(-4, 4),
					Random.new():NextNumber(-4, 4)
				)

				EmitterManager.Emit("ImpactExplosion", CFrame.new(self.Model.HumanoidRootPart.Position + vector3), 3)

				Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

				self:Delay(0.2)
			end
		end
	}

	self.Model.Head.Taunt:Play()

	function self.OnStepFunction(p)
		if self.barrageState and not self.dead then
			local humanoidRootPart = self.Model.HumanoidRootPart

			local v = workspace:GetServerTimeNow() - self.laserStarted
			local v2 = math.sin(v * 2 * GameState.TimeScale) * 0.7853981633974483

			for i = 1, self.ControllerStats.laserCount do
				local child = cannons:FindFirstChild("Cannon" .. i)
				local child2 = humanoidRootPart:FindFirstChild("BeamEnd" .. i)

				if not (child and child2) then
					continue
				end

				local v3 = math.noise(v * 4 * GameState.TimeScale + i * 2342 * 0.01) * self.ControllerStats.laserRadius
				local v4 = math.noise(v * 4 * GameState.TimeScale + i * 2345931 * 0.01) * self.ControllerStats.laserRadius

				local v5 = humanoidRootPart.CFrame * CFrame.Angles(0, v2, 0) * CFrame.new(0, 0, -self.ControllerStats.laserRange) + Vector3.new(v3, 0, v4)

				child2.WorldCFrame = child2.WorldCFrame:Lerp(CFrame.new(v5.Position), p * 6)
			end
		end
	end
end

return Animator