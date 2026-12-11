local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animationController = self.Model:WaitForChild("AnimationController")
	local animations = self.Model:WaitForChild("Animations")
	local primaryPart = self.Model.PrimaryPart

	self._animations = {}

	for _, child in animations:GetChildren() do
		local v = Animation.new({ Target = animationController, Track = child, Preload = true })

		self._animations[child.Name] = v
	end

	self.Executables = {
		Attack = function(vector3: Vector3, p: number)
			local beamStart = self.Model.BeamStart
			local beamEnd = self.Model.BeamEnd
			local v = workspace:GetServerTimeNow() - p
			local v2 = math.max(self.Stats.LaserTime - v, 0)
			local fov = self.Stats.FOV
			local range = self.Stats.Range
			local windup = self.Stats.Windup
			local rest = self.Stats.Rest
			local face = self:Face(vector3, TweenInfo.new(windup))
			local v3 = face * CFrame.Angles(0, math.rad(fov / 2), 0)

			local v4 = EasySound.Create({
				id = 103049083952231,
				volume = 0.5,
				destroyOnEnd = true,
				soundGroupName = "Enemies",
				playbackSpeed = 0.7,
				parent = primaryPart
			})

			local attackIntro = self._animations.AttackIntro
			attackIntro:Play()

			attackIntro:AdjustSpeed(1 / (windup / attackIntro.Controller.Length))

			EmitterManager.toggle(beamStart, true)

			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = range,
				initialAngle = 0,
				desiredAngle = fov,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = windup + v2,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = CFrame.new(primaryPart.Node.WorldPosition) * face.Rotation
			})

			TimescaleUtilities.Wait(windup)

			local attackLoop = self._animations.AttackLoop
			attackLoop:Play()

			attackLoop:AdjustSpeed(1 / (v2 / attackLoop.Controller.Length))

			v4:Play()

			EmitterManager.toggle(beamEnd, true)
			beamEnd.Position = beamStart.Position

			local total = 0
			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
				if not self:IsAlive() then
					return
				end

				local v5 = dt * GameState.TimeScale

				local v6 = total / v2
				local value = TweenService:GetValue(
					v6 < 0.5 and math.min(v6 * 2, 1) or math.max(1 - (v6 - 0.5) * 2, 0),
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				)

				local v7 = -fov * value or range

				local v8 = v3 * CFrame.Angles(0, math.rad(v7), 0) * CFrame.new(0, 0, -range)

				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = { workspace.Ground }
				local v9 = Vector3.new(0, 1, 0) * -self.Height
				local raycastResult = workspace:Raycast(v8.Position, v9, raycastParams)

				beamEnd.Position = raycastResult and raycastResult.Position or v8.Position + v9

				total += v5
			end)

			TimescaleUtilities.Wait(v2)

			renderSteppedConnection:Disconnect()
			EmitterManager.toggle(beamStart, false)
			EmitterManager.toggle(beamEnd, false)

			local attackOutro = self._animations.AttackOutro
			attackOutro:Play()

			attackOutro:AdjustSpeed(1 / (rest / attackOutro.Controller.Length))
		end,
		Death = function()
			self._animations.Death:Play()
		end
	}
end

return Animator