local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local Bezier = require(ReplicatedStorage.Shared.Modules.Bezier)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.EasySound)
local EffectsController = require(ReplicatedStorage.Client.Controllers.Game.EffectsController)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local VignetteStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.VignetteStore)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local Death2 = ReplicatedStorage.Assets.Effects.Mob.FallenKing.Death2
local riftWalker = ReplicatedStorage.Assets.Effects.Mob["Rift Walker"]

local Animator = {}
Animator.__index = Animator

local v = {
	["NullBeam Part1"] = 71514402882000,
	["NullBeam Part2"] = 111728440432469,
	["Dimensional Shift Part2"] = 114756846070566,
	["Dimensional Shift Part1"] = 125291422027143,
	["Null Invasion Part2"] = 104667911030054,
	["Null Invasion Part1"] = 138517591771282,
	["Dimensional Discharge Boom"] = 77202367836813,
	["Dimensional Discharge Part3"] = 99730488724237,
	["Dimensional Discharge Part2"] = 133047156486987,
	["Dimensional Discharge Part1"] = 128846094594271,
	MumbleLoop = 94527264236708,
	BubbleLoop = 102792775961064,
	BubbleAttack = 88419329428080,
	BubbleExplosion = 91473316323773,
	TrailLoop = 104509335480882,
	Exo = 126161369679113,
	Rage = 97163080605746,
	Dead = 81703029573794
}

function Animator:Initialize()
	local random = Random.new()
	local animations = self.Model.Animations

	self.stateManager = StateManager.new()

	local RiftWalkerAnimatorStates = require(script:WaitForChild("RiftWalkerAnimatorStates"))
	self.stateManager:addStates(RiftWalkerAnimatorStates)

	self.animations = {}
	self.sounds = {}

	self._portalMaid = Maid.new()
	self.Maid:Mark(self._portalMaid)

	task.defer(function()
		self.WalkTrack:GetMarkerReachedSignal("Stomp"):Connect(function()
			local sound = self.sounds["Stomp" .. math.random(1, 2)]

			if sound then
				sound:Play()
			end
		end)
	end)

	for _, child in animations:GetChildren() do
		local v2 = Animation.new({
			Track = child,
			Target = self.Model.AnimationController.Animator,
			IgnorePriority = true,
			Preload = true
		})

		self.animations[child.Name] = v2
	end

	for k, v2 in v do
		local create = Create("Sound", {
			Name = k,
			SoundId = "rbxassetid://" .. tostring(v2),
			Volume = k == "Exo" and 0.7 or 3.5,
			Looped = string.match(k, "Loop$")
		})

		create.Parent = self.Model.PrimaryPart

		if k == "Exo" then
			create.Parent = workspace
		end

		self.sounds[k] = create
	end

	function self._waitForAnimation(p, p2: number, p3)
		if not p.Replicator:Get("RageWalk") then
			if p3 then
				TimescaleUtilities.Delay(p2, p3)
			else
				TimescaleUtilities.Wait(p2)
			end
		end
	end

	function self._playAnimation(p, p2, _)
		local animation = p.animations[p2]

		if animation then
			if not p.Replicator:Get("RageWalk") then
				local walkEnd = p.animations.WalkEnd
				walkEnd:Play()
				walkEnd.Controller.Stopped:Wait()
			end

			p.animations.standingStill:Play()
			animation:Play()
		end
	end

	function self._continueWalk(p)
		if not p.Replicator:Get("RageWalk") then
			p.animations.WalkIntro:Play(0)
		end

		p.animations.standingStill:Stop(1)
	end

	function Animator:_createBeam(p, p2)
		local clone = Death2:Clone()
		clone.Cylinder.Size = Vector3.new(p2, 400, p2)
		clone.Cylinder.Transparency = 0.5
		clone.flip.Transparency = 0.8
		clone.flip.Size = Vector3.new(p2 + 5, 400, p2 + 5)

		clone:PivotTo(p * clone:GetPivot().Rotation)

		return clone
	end

	function Animator:_flash()
		local exposureCompensation = Lighting.ExposureCompensation

		TweenService:Create(Lighting, TweenInfo.new(0.06), { ExposureCompensation = 2 }):Play()
		TimescaleUtilities.Delay(0.06, function()
			TweenService:Create(Lighting, TweenInfo.new(6, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				ExposureCompensation = exposureCompensation
			}):Play()
		end)
	end

	function Animator._animateVignette(_, data)
		VignetteStore.setAnimationData({
			transparency = data.transparency,
			tweenInfo = data.tweenInfo,
			color = data.color
		})
	end

	local riftWalkerCC = Instance.new("ColorCorrectionEffect")
	riftWalkerCC.Parent = Lighting
	riftWalkerCC.Name = "RiftWalkerCC"

	self.Maid:Mark(function()
		riftWalkerCC:Destroy()
	end)

	function Animator._animateCC(_, p)
		TweenService:Create(riftWalkerCC, p.tweenInfo, p.data):Play()
	end

	self.Executables = {
		LordExoFire = function()
			self.sounds.Exo:Stop()
		end,
		PathChange = function(pathName, pathDistance)
			self.PathDistance = pathDistance

			self.PathName = pathName
			self:RefreshPath(nil, nil, true)

			local position = self.Position
			local scalar = self.Path:GetScalar(pathDistance + 1)

			self.LastPosition = scalar

			local cframe = CFrame.new(position, scalar) * CFrame.new(0, self.Height + 1, 0)

			EffectsController.GroundSmash(CFrame.new(position), 50)

			local folder = self:_createBeam(CFrame.new(position), 50)
			folder.Parent = workspace.Trash

			for _, part in folder:GetDescendants() do
				if part:IsA("BasePart") then
					TweenService:Create(part, TweenInfo.new(0.3), { Size = Vector3.new(0, 400, 0) }):Play()
				end
			end

			self:_flash()

			local clone = riftWalker.LaneSwitch:Clone()
			clone.Parent = workspace.Trash
			clone:PivotTo(self.Model.PrimaryPart.CFrame)
			EmitterManager.manualEmit(clone)
			TimescaleUtilities.CleanUp(clone, 3)

			self.Model.PrimaryPart.CFrame = cframe

			TimescaleUtilities.CleanUp(folder, 0.5)
		end,
		SpawnPortal = function(p)
			task.spawn(function()
				for _ = 1, 4 do
					local worldPosition = self.Model.StaffGlow.Value.WorldPosition

					local v2 = p.position + Vector3.new(random:NextNumber(-20, 20), 10, random:NextNumber(-20, 20))

					local v3 = (p.position + v2) / 2 + Vector3.new(
						random:NextNumber(-12, 12),
						15,
						random:NextNumber(-12, 12)
					)

					local v4 = p.position + Vector3.new(0, 4, 0)

					local v5 = Bezier.new(worldPosition, v2, v3, v4)

					local clone = riftWalker.Trail:Clone()
					clone.Position = v5:Get(0)
					clone.Parent = workspace.Trash

					local total = 0
					local heartbeatConnection = nil
					heartbeatConnection = RunService.Heartbeat:Connect(function(dt: number)
						total += dt * 2 * GameState.TimeScale
						local v6 = math.clamp(total, 0, 1)

						clone.Position = v5:Get(v6)

						if v6 >= 1 then
							heartbeatConnection:Disconnect()
							TimescaleUtilities.CleanUp(clone, 2)
						end
					end)
					TimescaleUtilities.Wait(random:NextNumber(0.1, 0.2))
				end
			end)

			local clone = riftWalker.PortalEffects.BeforeSpawn:Clone()
			local clone2 = riftWalker.PortalEffects.Portal:Clone()

			clone:ScaleTo(0.01)
			clone.Parent = workspace.Trash

			local cframe = CFrame.new(0, 4, 0)

			local v2 = CFrame.new(p.position, p.lookAt) * cframe
			clone:PivotTo(v2)

			local v3 = { size = 0.01 }

			local v4 = { size = 0.01 }

			spr.target(v3, 0.58, 2, { size = 1 })

			self._portalMaid:Mark(RunService.Heartbeat:Connect(function(_: number)
				clone:ScaleTo((math.max(v3.size, 0.01)))
				clone2:ScaleTo((math.max(v4.size, 0.01)))
			end))

			self:Delay(1.3, function()
				TweenService:Create(clone.BeforeSpawn.Attachment.PointLight, TweenInfo.new(0.05), {
					Brightness = 10
				}):Play()

				TimescaleUtilities.Delay(0.05, function()
					TweenService:Create(
						clone.BeforeSpawn.Attachment.PointLight,
						TweenInfo.new(1, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
						{ Brightness = 1 }
					):Play()
				end)

				self:CameraShake(1)

				for _, emitter in clone:GetDescendants() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end

				local clone3 = riftWalker.ExplosionEffect:Clone()
				clone3.Parent = workspace.Trash
				clone3:PivotTo(v2)
				EmitterManager.manualEmit(clone3)

				clone2:PivotTo(v2)
				clone2.Parent = workspace.Trash

				spr.target(v4, 0.2, 1, { size = 1 })

				TimescaleUtilities.Wait(6)

				spr.target(v4, 0.2, 1, { size = 0 })

				spr.target(v3, 0.58, 2, { size = 0 })

				TimescaleUtilities.Delay(2, function()
					clone2:Destroy()
					self._portalMaid:Sweep()
				end)
			end)
		end,
		ChangeState = function(currentStateName: string, ...)
			if self._currentStateName == currentStateName then
				return
			end

			warn("changing state", currentStateName)
			self.stateManager:changeState(currentStateName, self, ...)
			self._currentStateName = currentStateName
		end
	}

	self.stateManager:changeState("Walk", self)
	self._currentStateName = "Walk"
end

function Animator:CameraShake(p: number)
	Shaker:Shake({ p, 10, 0.1, 1 }, 0.2, 0.5)
end

function Animator.CreateAreaIndicator(_, data)
	local areaIndicator = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(areaIndicator, {
		type = data.angle < 360 and "normal" or "full",
		radius = data.radius,
		initialAngle = data.angle < 360 and 0 or false,
		desiredAngle = data.angle < 360 and data.angle,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = data.angle < 360 and data.cframe,
		position = data.angle == 360 and data.cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = data.openTime
	})

	TimescaleUtilities.Delay(data.openTime + 1, function()
		AreaIndicatorStore.remove(areaIndicator)
	end)

	return areaIndicator
end

return Animator