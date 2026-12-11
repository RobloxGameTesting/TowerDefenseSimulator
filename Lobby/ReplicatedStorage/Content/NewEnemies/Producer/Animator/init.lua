local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local module = require("@self/ProducerAnimatorStates")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

local Producer = ReplicatedStorage.Assets.Effects.Mob.Producer

local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local primaryPart = self.Model.PrimaryPart
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self.stateManager = StateManager.new()

	for _, v in module do
		self.stateManager:addState(v)
	end

	self.stateManager:changeState("Walk", self)

	self.animations = {}

	for _, animation in animations:GetChildren() do
		if not animation:IsA("Animation") then
			continue
		end

		local v = Animation.new({
			Target = animationController,
			Track = animation,
			Preload = true,
			Entity = self
		})

		self.animations[animation.Name] = v
	end

	self._stateThread = task.spawn(function()
		while task.wait() and self:IsAlive() do
			if #self.stateManager.queue > 0 then
				self.stateManager:update()
			end
		end
	end)

	self.Executables = {
		Death = function()
			self.stateManager:changeState("Death", self)
		end,
		QueueState = function(p: string, p2)
			self.stateManager:enqueueState(p, self, p2)
		end,
		AngledHitscan = function(data)
			local v = workspace:GetServerTimeNow() - data.timestamp
			self:areaIndicator({
				cframe = CFrame.new(primaryPart.Node.WorldPosition) * data.cframe.Rotation,
				radius = data.range,
				angle = data.angle,
				lifeTime = math.max(data.lifetime - v, 0)
			})
		end,
		Clapboard = function(p)
			local v = workspace:GetServerTimeNow() - p.timestamp
			local v2 = math.max(p.windup - v, 0)
			local v3 = v2 * 0.6
			local v4 = v2 - v3

			local clone = Producer.Clapper:Clone()
			clone.Parent = workspace.CurrentCamera

			local animationController2 = clone:WaitForChild("AnimationController")
			local v5 = Animation.new({
				Target = animationController2,
				Track = clone:WaitForChild("Anticipation"),
				Preload = true,
				Entity = self
			})

			local v6 = Animation.new({
				Target = animationController2,
				Track = clone:WaitForChild("Action"),
				Preload = true,
				Entity = self
			})

			self:Wait(v3)

			if v2 > 0 then
				while v5.Controller.Length == 0 do
					task.wait()
				end

				v5:Play(0)
				v5:AdjustSpeed(v5.Controller.Length / v4)
			end

			local renderSteppedConnection = RunService.RenderStepped:Connect(function()
				local cframe = workspace.CurrentCamera.CFrame
				clone:PivotTo(CFrame.lookAt((cframe * CFrame.new(0, 0, -0.25)).Position, cframe.Position))
			end)

			local sound = clone.PrimaryPart:WaitForChild("Sound")
			sound.PlaybackSpeed = GameState.TimeScale
			sound:Play()

			v6.Controller:GetMarkerReachedSignal("Clap"):Connect(function()
				Shaker:Shake({ 2, 30, 0, 2 }, 0, 2)

				local colorCorrection = Lighting:FindFirstChild("ColorCorrection")

				if colorCorrection then
					local clonedColorCorrection = colorCorrection:Clone()
					local contrast = clonedColorCorrection.Contrast
					local saturation = clonedColorCorrection.Saturation
					clonedColorCorrection.Name = "ClonedColorCorrection"
					clonedColorCorrection.Contrast = -2
					clonedColorCorrection.Saturation = -1
					clonedColorCorrection.Parent = Lighting

					colorCorrection.Enabled = false

					TweenService:Create(clonedColorCorrection, TweenInfo.new(0.5), {
						Contrast = contrast,
						Saturation = saturation
					}):Play()

					task.wait(0.5)

					clonedColorCorrection:Destroy()
					colorCorrection.Enabled = true
				end
			end)

			TimescaleUtilities.Delay(v4, function()
				v6:Play()
				self:Wait(v6.Controller.Length * 0.9)
				renderSteppedConnection:Disconnect()
				clone:Destroy()
			end)
		end,
		Spotlight = function(vector3: Vector3)
			local radius = self.Stats.Abilities.Spotlight.Radius

			if self._debuffSpotlight then
				local integer = Random.new():NextInteger(0, 1)
				local p = self._debuffSpotlightSpr.p
				local magnitude = (vector3 - p).Magnitude
				local lookVector = (CFrame.lookAt(p, vector3) * CFrame.Angles(0, math.rad(math.pow(-1, integer) * 45), 0)).LookVector
				local v = lookVector ~= lookVector and Vector3.new(0, 0, 0) or lookVector
				self._debuffSpotlightSpr.t = vector3
				self._debuffSpotlightSpr.v += v * (magnitude * 10)
			else
				local spotlight = self:createSpotlight(vector3, radius, true)
				self._debuffSpotlight = spotlight

				local debuffSpotlightSpr = SpringClass.new(Vector3.new(), 0.25, 10)
				debuffSpotlightSpr.p = spotlight.Position
				debuffSpotlightSpr.t = spotlight.Position

				local beamStart = spotlight:WaitForChild("BeamEnd"):WaitForChild("BeamStart")
				local v = SpringClass.new(Vector3.new(), 0.25, 5)
				v.p = beamStart.WorldPosition
				v.t = beamStart.WorldPosition

				self._debuffSpotlightSpr = debuffSpotlightSpr

				self.Maid:Mark(RunService.RenderStepped:Connect(function()
					if spotlight:IsDescendantOf(game) then
						spotlight:PivotTo(CFrame.new(debuffSpotlightSpr.p + Vector3.new(0, 0.01, 0)))

						v.t = Vector3.new(debuffSpotlightSpr.p.X, v.p.Y, debuffSpotlightSpr.p.Z)
						beamStart.WorldCFrame = CFrame.lookAt(v.p, debuffSpotlightSpr.p)
					end
				end))
			end
		end
	}

	self.OnDestroy:Connect(function()
		if self._spotlightPart then
			self._spotlightPart:Destroy()
			self._spotlightPart = nil
		end

		if self._stateThread then
			task.cancel(self._stateThread)
			self._stateThread = nil
		end
	end)
end

function Animator:areaIndicator(data)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = "normal",
		radius = data.radius,
		initialAngle = 0,
		desiredAngle = data.angle,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.lifeTime,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = data.cframe
	})
end

function Animator:createSpotlight(vector3: Vector3, p: number, flag: boolean)
	local width = p * 2 * 1.33
	local vector3_2 = Vector3.new(0.001, width, width)
	local clone

	if flag then
		clone = Producer.DebuffSpotlight:Clone()
	else
		clone = Producer.ProducerSpotlight:Clone()
	end

	clone.Size = Vector3.new(0.001, 0.001, 0.001)

	local lightRay = clone.LightRay
	local width0 = lightRay.Width0
	lightRay.Width0 = 0
	lightRay.Width1 = 0
	clone.Parent = workspace.CurrentCamera

	clone.CFrame = CFrame.new(vector3 + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, 0, 1.5707963267948966)

	TweenService:Create(clone, TweenInfo.new(1), { Size = vector3_2 }):Play()

	TweenService:Create(lightRay, TweenInfo.new(1), { Width0 = width0, Width1 = width }):Play()

	local canvasGroup = clone.SurfaceGui.CanvasGroup
	canvasGroup.Transparency = 1
	TweenService:Create(canvasGroup, TweenInfo.new(3), { GroupTransparency = 0 }):Play()

	self.Maid:Mark(clone)

	return clone
end

return Animator