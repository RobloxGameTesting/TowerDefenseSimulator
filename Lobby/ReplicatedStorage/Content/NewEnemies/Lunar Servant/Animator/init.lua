local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animation = require(ReplicatedStorage.Shared.Modules.Animation)
local Effects = require(script.Effects)
local Geometry = require(script.Parent.Geometry)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local ThrowGizmo = require(script.ThrowGizmo)

local lunarServant = ReplicatedStorage.Assets.Effects.Mob["Lunar Servant"]

local v = {
	StaffThrow = { name = "Ability", priority = Enum.AnimationPriority.Action },
	Summon = { name = "Summon", priority = Enum.AnimationPriority.Action },
	Death = { name = "Death", priority = Enum.AnimationPriority.Action4 }
}

local raycastParams = RaycastParams.new()
raycastParams.FilterType = Enum.RaycastFilterType.Include

local Animator = {}
Animator.__index = Animator

local function groundBelow(scalar: Vector3)
	local children = {}

	for _, childName in { "Map", "Ground" } do
		local child = workspace:FindFirstChild(childName)

		if child then
			table.insert(children, child)
		end
	end

	raycastParams.FilterDescendantsInstances = children
	local raycastResult = workspace:Raycast(scalar + Vector3.new(0, 10, 0), -Vector3.new(0, 20, 0), raycastParams)

	if raycastResult then
		return raycastResult.Position + Vector3.new(0, 0.05, 0)
	end

	return scalar
end

function Animator:_clearCast()
	local cast = self._cast

	if cast then
		self._cast = nil
		cast.maid:Sweep()
	end
end

function Animator:_startAnimation(state)
	local animation = self._animations[state.snapshot.name]

	if not animation then
		return
	end

	state.animation = animation
	state.track = animation:Play(0.1)
	state.maid:Mark(function()
		animation:Stop(0.1)
	end)
end

function Animator:_spawnPoints(items)
	local points = {}

	for _, item in items do
		table.insert(points, groundBelow(self.Path:GetScalar(item.distance, item.offset)))
	end

	return points
end

function Animator:_receiveCast(snapshot)
	if not self._alive then
		return
	end

	if not snapshot then
		self:_clearCast()
		return
	end

	if self._cast and self._cast.snapshot.revision == snapshot.revision then
		return
	end

	self:_clearCast()

	if math.max(0, ServerTicks.getTime() - snapshot.startedAt) >= snapshot.duration then
		return
	end

	local cast = { snapshot = snapshot, maid = Maid.new() }
	self._cast = cast
	self:_startAnimation(cast)

	if snapshot.name == "StaffThrow" then
		self:Face(snapshot.throw.bounces[1])
		self._forcePositionChanged = true
		cast.flight = Effects.staffFlight(snapshot.throw, groundBelow)
		local telegraph = Effects.telegraph(lunarServant.Staff, lunarServant.Path, cast.flight)
		cast.telegraph = telegraph
		cast.maid:Mark(function()
			telegraph:Destroy()
		end)
		cast.maid:Mark(ThrowGizmo.track(cast))
	elseif snapshot.name == "Summon" then
		local portal = Effects.portal(
			lunarServant.Summon,
			snapshot.portal,
			self:_spawnPoints(snapshot.summons),
			snapshot.spawnInterval,
			snapshot.windupTime
		)

		cast.portal = portal
		cast.maid:Mark(function()
			portal:Destroy()
		end)
	end

	self:_stepCast()
end

function Animator:_strikeTowers(state, p: number, flag: boolean?)
	local throw = state.snapshot.throw

	while state.strikes < #throw.bounces and Geometry.strikeTime(throw, state.strikes + 1) <= p do
		state.strikes += 1
		state.telegraph:Clear(state.strikes)

		if not flag then
			Effects.strike(lunarServant.Staff, state.flight.bounces[state.strikes])
		end
	end
end

function Animator:_stepThrow(state, p: number)
	local throw = state.snapshot.throw
	local windupTime = state.snapshot.windupTime
	local flightTime = Geometry.flightTime(throw)
	local v2 = p - windupTime
	local v3

	if v2 >= 0 then
		v3 = v2 < flightTime
	else
		v3 = false
	end

	local heldStaff = self._heldStaff

	if v3 and not state.staff and heldStaff then
		local staff = Effects.staff(lunarServant.Staff, state.flight)
		state.staff = staff
		state.strikes = 0
		self:_strikeTowers(state, v2, true)
		heldStaff.LocalTransparencyModifier = 1
		state.maid:Mark(function()
			heldStaff.LocalTransparencyModifier = 0

			if not state.caught then
				staff:Destroy()
			end
		end)
	end

	if not state.staff or state.caught then
		return
	end

	if v3 then
		state.staff:Step(v2)
		self:_strikeTowers(state, v2)
	else
		state.caught = true
		state.staff:Release()
		heldStaff.LocalTransparencyModifier = 0
	end
end

function Animator:_stepCast()
	local cast = self._cast

	if not (self._alive and cast) then
		return
	end

	local snapshot = cast.snapshot
	local v2 = math.max(0, ServerTicks.getTime() - snapshot.startedAt)

	if snapshot.duration <= v2 then
		self:_clearCast()
		return
	end

	if cast.track and cast.track.Length > 0 and not cast.clipSpeed then
		cast.clipSpeed = cast.track.Length / snapshot.duration
		cast.animation:AdjustSpeed(cast.clipSpeed)
		cast.track.TimePosition = v2 * cast.clipSpeed
	end

	if snapshot.name == "StaffThrow" then
		self:_stepThrow(cast, v2)
	elseif cast.portal then
		cast.portal:Step(v2)
	end
end

function Animator:Initialize()
	self._alive = true
	self._heldStaff = self.Model:FindFirstChild("LS_Staff")
	self._animations = {}

	for k, v2 in v do
		local child = self.Model.Animations:FindFirstChild(v2.name)

		if child then
			self._animations[k] = Animation.new({
				Track = child,
				Target = self.AnimationAnimator,
				Entity = self,
				IgnorePriority = true,
				Preload = true,
				Properties = { Looped = false, Priority = v2.priority }
			})
		else
			warn(`Lunar Servant model is missing animation "{v2.name}"`)
		end
	end

	function self.StepAnimations()
		self:_stepCast()
	end

	local function cleanup()
		if not self._alive then
			return
		end

		self._alive = false
		self.StepAnimations = nil
		self:_clearCast()

		for _, animation in self._animations do
			animation:Stop(0)

			if animation.Controller then
				animation.Controller:Destroy()
			end
		end
	end
	self.Maid:Mark(cleanup)
	self.Maid:Mark(self.OnDestroy:Connect(cleanup))

	self.Maid:Mark(self.Replicator:GetStateChangedSignal("LunarServantCast"):Connect(function(p)
		self:_receiveCast(p)
	end))
	self:_receiveCast(self.Replicator:Get("LunarServantCast"))
end

return Animator