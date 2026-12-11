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

	local v = EasySound.Create({
		id = 121669762479854,
		volume = 0.5,
		destroyOnEnd = true,
		soundGroupName = "Enemies",
		parent = primaryPart
	})

	local v2 = EasySound.Create({
		id = 80045015557407,
		volume = 0.5,
		destroyOnEnd = true,
		looped = true,
		soundGroupName = "Enemies",
		parent = primaryPart
	})

	local v3 = EasySound.Create({
		id = 77702637301299,
		volume = 0.5,
		destroyOnEnd = true,
		soundGroupName = "Enemies",
		parent = primaryPart
	})

	self.Executables = {
		FireLaser = function(vector3: Vector3, p: number)
			local beamStart = self.Model.BeamStart
			local beamEnd = self.Model.BeamEnd
			local v4 = workspace:GetServerTimeNow() - p
			local v5 = math.max(self.Stats.LaserTime - v4, 0)
			local fov = self.Stats.FOV
			local range = self.Stats.Range
			local windup = self.Stats.Windup
			local rest = self.Stats.Rest
			local face = self:Face(vector3, TweenInfo.new(windup))
			local v6 = face * CFrame.Angles(0, math.rad(fov / 2), 0)

			local laserIntro = self._animations.LaserIntro
			laserIntro:Play()

			laserIntro:AdjustSpeed(1 / (windup / laserIntro.Controller.Length))

			v:Play()
			EmitterManager.toggle(beamStart, true)

			local guid = HttpService:GenerateGUID(false)
			AreaIndicatorStore.create(guid, {
				type = "normal",
				radius = range,
				initialAngle = 0,
				desiredAngle = fov,
				tweenInfo = TweenInfo.new(0.25),
				lifeTime = windup + v5,
				color3 = Color3.fromRGB(255, 0, 64),
				cframe = CFrame.new(primaryPart.Node.WorldPosition) * face.Rotation
			})

			TimescaleUtilities.Wait(windup)

			local laserMid = self._animations.LaserMid
			laserMid:Play()

			laserMid:AdjustSpeed(1 / (v5 / laserMid.Controller.Length))

			v2:Play()

			EmitterManager.toggle(beamEnd, true)
			beamEnd.Position = beamStart.Position

			local total = 0
			local renderSteppedConnection = RunService.RenderStepped:Connect(function(dt: number)
				if not self:IsAlive() then
					return
				end

				local v7 = dt * GameState.TimeScale

				local v8 = total / v5
				local value = TweenService:GetValue(
					v8 < 0.5 and math.min(v8 * 2, 1) or math.max(1 - (v8 - 0.5) * 2, 0),
					Enum.EasingStyle.Sine,
					Enum.EasingDirection.InOut
				)

				local v9 = -fov * value or range

				local v10 = v6 * CFrame.Angles(0, math.rad(v9), 0) * CFrame.new(0, 0, -range)

				local raycastParams = RaycastParams.new()
				raycastParams.FilterType = Enum.RaycastFilterType.Include
				raycastParams.FilterDescendantsInstances = { workspace.Ground }
				local v11 = Vector3.new(0, 1, 0) * -self.Height
				local raycastResult = workspace:Raycast(v10.Position, v11, raycastParams)

				beamEnd.Position = raycastResult and raycastResult.Position or v10.Position + v11

				total += v7
			end)

			TimescaleUtilities.Wait(v5)

			renderSteppedConnection:Disconnect()
			EmitterManager.toggle(beamStart, false)
			EmitterManager.toggle(beamEnd, false)

			local laserOutro = self._animations.LaserOutro
			laserOutro:Play()

			laserOutro:AdjustSpeed(1 / (rest / laserOutro.Controller.Length))

			v3:Play()
			v2:Stop()
		end,
		Death = function()
			self._animations.Death:Play()
		end
	}
end

return Animator