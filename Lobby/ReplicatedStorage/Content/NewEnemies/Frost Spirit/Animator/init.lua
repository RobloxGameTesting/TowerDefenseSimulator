local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)

local AreaIndicatorStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.AreaIndicatorStore)
local EmitterManager = require(ReplicatedStorage.Shared.Modules.EmitterManager)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)
local StateManager = require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)
local CurrentCamera = workspace.CurrentCamera
local random = Random.new()
local Animator = {}
Animator.__index = Animator

function Animator:Initialize()
	local animations = self.Model:WaitForChild("Animations")
	local animationController = self.Model:WaitForChild("AnimationController")

	self._stateManager = StateManager.new()
	self._animations = {}
	self._beamModel = nil
	self._acceptBeamPositions = false

	local FrostSpiritAnimatorStates = require(script:WaitForChild("FrostSpiritAnimatorStates"))

	for _, frostSpiritAnimatorState in pairs(FrostSpiritAnimatorStates) do
		self._stateManager:addState(frostSpiritAnimatorState)
	end

	for _, child in ipairs(animations:GetChildren()) do
		local v = Animation.new({
			Track = child,
			Target = animationController,
			IgnorePriority = child.Name == "LeapLoop",
			Entity = self
		})

		self._animations[child.Name] = v
	end

	self.Executables = {
		IceStorm = function(items)
			for _, item in items do
				TimescaleUtilities.Delay(item.delay, function()
					local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.Shards:GetChildren()[random:NextInteger(1, 2)]:Clone()
					local v = ItemDrop.GetTimeToDestinationWithGV(
						item.startPosition,
						item.endPosition,
						item.gravity,
						item.velocity
					) / item.dtMultiplier

					clone.CFrame = CFrame.new(item.startPosition)
					clone.Parent = workspace
					self:_showAreaIndicator(0, item.radius, CFrame.new(item.endPosition), v)

					ItemDrop.Drop(
						item.startPosition,
						item.endPosition,
						clone,
						item.dtMultiplier,
						item.gravity,
						item.velocity,
						function(_, p, p2)
							return CFrame.new(p2, p).Rotation * CFrame.Angles(1.5707963267948966, 0, 0)
						end
					):andThen(function()
						for _, effect in clone:GetDescendants() do
							if effect:IsA("Beam") or effect:IsA("Trail") then
								effect.Enabled = false
							end
						end

						clone.Transparency = 1
						TimescaleUtilities.CleanUp(clone, 3)
						EmitterManager.Emit("FrostExplosion", CFrame.new(item.endPosition), 1)
					end)
				end)
			end
		end,
		ChangeState = function(p: string, ...)
			self._stateManager:changeState(p, self, ...)
		end,
		LaneSwap = function(pathName: string, pathDistance: number)
			self.PathName = pathName
			self.PathDistance = pathDistance
			self:RefreshPath(nil, nil, true)
		end,
		AreaIndicator = function(p: number, p2: number, cframe: CFrame, p3: number)
			self:_showAreaIndicator(p, p2, cframe, p3)
		end,
		BeamPosition = function(vector3: Vector3?)
			self:_setBeamPosition(vector3)
		end
	}

	local timeSpawned = self.Replicator:WaitForState("TimeSpawned")

	if workspace:GetServerTimeNow() - timeSpawned < 0.5 then
		self:changeState("Spawn")
	else
		self:changeState("Walk")
	end
end

function Animator:_showAreaIndicator(p: number, radius: number, cframe: CFrame, lifeTime: number)
	local guid = HttpService:GenerateGUID(false)
	AreaIndicatorStore.create(guid, {
		type = p > 0 and "normal" or "full",
		radius = radius,
		initialAngle = p > 0 and 0 or false,
		desiredAngle = p > 0 and p,
		color3 = Color3.fromRGB(255, 0, 64),
		cframe = p > 0 and cframe,
		position = p == 0 and cframe.Position,
		tweenInfo = TweenInfo.new(0.25),
		lifeTime = lifeTime
	})

	TimescaleUtilities.Delay(lifeTime + 1, function()
		AreaIndicatorStore.remove(guid)
	end)
end

function Animator:_createBeam()
	local value = self.Model.Configuration.Attachments.BeamStart.Value
	local clone = ReplicatedStorage.Assets.Effects.Mob.FrostSpirit.FrostBeam:Clone()
	clone:PivotTo(value.WorldCFrame * CFrame.new(0, -0.1, -0.5))
	clone.Start.Head.Part1 = self.Model.HeadPart
	clone.End.Position = clone.Start.Position
	clone.Parent = self.Model

	self._beamModel = clone
	self.Maid:Mark(clone)

	return clone
end

function Animator:_beginBeam()
	self:_cleanupBeam(true)
	self:_stopLaserSweepLoopSound()
	self._acceptBeamPositions = true
end

function Animator:_cleanupBeam(flag: boolean?)
	self._acceptBeamPositions = false
	local beamModel = self._beamModel
	self._beamModel = nil

	if not beamModel then
		return
	end

	if beamModel.Parent and not flag then
		beamModel.Parent = CurrentCamera
		local head = beamModel.Start:FindFirstChild("Head")

		if head then
			head:Destroy()
		end

		beamModel.Start.Anchored = true
		EmitterManager.toggle(beamModel, false)

		TimescaleUtilities.Delay(3, function()
			self.Maid:Unmark(beamModel)
			beamModel:Destroy()
		end)
		return
	end

	self.Maid:Unmark(beamModel)
	beamModel:Destroy()
end

function Animator:_stopLaserSweepLoopSound()
	local laserSweepLoopSound = self._laserSweepLoopSound
	self._laserSweepLoopSound = nil

	if laserSweepLoopSound then
		laserSweepLoopSound:Stop()
	end
end

function Animator:_setBeamPosition(position2: Vector3?)
	if not position2 then
		self:_cleanupBeam()
		return
	end

	if not self._acceptBeamPositions then
		return
	end

	local v = self._beamModel

	if not (v and v.Parent) then
		if v then
			self:_cleanupBeam(true)
		end

		v = self:_createBeam()
	end

	local primaryPart = self.Model.PrimaryPart
	local position = primaryPart.Position
	spr.target(v.End, 1, 2.5, { Position = position2 })

	TweenService:Create(primaryPart, TweenInfo.new(0.1, Enum.EasingStyle.Linear), {
		CFrame = CFrame.lookAt(position, (Vector3.new(position2.X, position.Y, position2.Z)))
	}):Play()

	Shaker:Shake({ 0.5, 10, 0, 1.5 }, 0.5, 1, { position = position2, radius = 100 })
end

function Animator:changeState(p: string, ...)
	self._stateManager:changeState(p, self, ...)
end

function Animator:playAnimation(p: string, p2: number?)
	local animation = self._animations[p]

	if animation then
		return animation:Play(p2)
	end

	warn(`{p} is not a valid animation of Frost Spirit`)
	return nil
end

function Animator.face(p, vector3: Vector3, value: number)
	local position = p.Model.PrimaryPart.Position
	local cframe = CFrame.lookAt(position, (Vector3.new(vector3.X, position.Y, vector3.Z)))

	TweenService:Create(
		p.Model.PrimaryPart,
		TweenInfo.new(value or 0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
		{ CFrame = cframe }
	):Play()

	return cframe
end

function Animator:getCurrentStateName()
	return self._stateManager.currentState.name
end

return Animator