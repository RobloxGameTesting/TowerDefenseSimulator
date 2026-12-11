local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local Animator = {}

Animator.__index = Animator

function Animator:Initialize()
	self._attackAnimation = Animation.new({
		Track = self.Model.Animations.Blast,
		Target = self.Model.AnimationController.Animator,
		Preload = true
	})

	self._stateManager = StateManager.new()
	self._connection = nil

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Map") }

	function self:_toggleEffects(enabled: boolean)
		for _, effect in self.Model.Core.Start:GetChildren() do
			if effect:IsA("Beam") or effect:IsA("ParticleEmitter") then
				effect.Enabled = enabled
			end
		end

		for _, child in self.Model.HumanoidRootPart.BeamEnd:GetChildren() do
			if not (child:IsA("Beam") or child:IsA("ParticleEmitter") or child:IsA("PointLight")) then
				continue
			end

			child.Enabled = enabled
		end
	end

	self._stateManager:addStates({
		{
			name = "Walking",
			onEnter = function()
				if self._connection then
					self:_toggleEffects(false)
					self._connection:Disconnect()

					self.Model.HumanoidRootPart.Loop:Stop()
					self.Model.HumanoidRootPart.Outro:Play()

					self.Model.Torso.Flash.FX:Emit(1)
					TweenService:Create(
						self.Model.Torso.Flash.Light,
						TweenInfo.new(2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 0 }
					):Play()
				end

				self._attackAnimation:Stop(0.5)
			end
		},
		{
			name = "Attacking",
			onEnter = function(_)
				self._attackAnimation:Play()

				task.spawn(function()
					self:Delay(0.4)
					self.Model.HumanoidRootPart.Intro:Play()
				end)

				self:Delay(0.8)

				self.Model.Torso.Flash.FX:Emit(2)

				TweenService:Create(self.Model.Torso.Flash.Light, TweenInfo.new(0.5), {
					Brightness = 8
				}):Play()

				self.Model.HumanoidRootPart.Loop:Play()

				Shaker:Shake({ 1, 30.5, 0.25, 0.1 }, 0.1, 3)

				self:_toggleEffects(true)

				if self._connection then
					self._connection:Disconnect()
					self._connection = nil
				end

				local position = self.Model.HumanoidRootPart.Position

				self._connection = RunService.Stepped:Connect(function(_, dt)
					if not self.currentTarget then
						return
					end

					if not self:IsAlive() then
						self._connection:Disconnect()
						return
					end

					local v = dt * GameState.TimeScale
					local v2 = math.sin(tick() * 12) * 2
					local v3 = math.cos(tick() * 8) * 2

					local v4 = self.currentTarget + Vector3.new(v2, 0, v3)

					local magnitude = (v4 - position).Magnitude

					local v5 = (v4 - position).Unit * magnitude + Vector3.new(v2, 0, v3)

					local raycastResult = workspace:Raycast(position, v5, raycastParams)

					if raycastResult and raycastResult.Instance.Transparency == 1 then
						raycastParams:AddToFilter({ raycastResult.Instance })
					end

					self.HumanoidRootPart.CFrame = self.HumanoidRootPart.CFrame:Lerp(
						CFrame.new(position, (Vector3.new(v4.X, position.Y, v4.Z))),
						v * 3
					)

					v4 = raycastResult and raycastResult.Position or v4

					self.Model.HumanoidRootPart.BeamEnd.WorldCFrame = self.Model.HumanoidRootPart.BeamEnd.WorldCFrame:Lerp(
						CFrame.new(v4),
						v * 30
					)
				end)
			end
		}
	})

	self.Executables = {
		ChangeState = function(p, ...)
			self._stateManager:changeState(p, ...)
		end,
		SetTarget = function(currentTarget)
			self.currentTarget = currentTarget
		end
	}
end

return Animator