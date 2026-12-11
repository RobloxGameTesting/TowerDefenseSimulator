local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")
local CatRom = require(ReplicatedStorage.Shared.Modules.CatRom)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function handleDamage(vector3: Vector3, p, damage)
	local targets = TeamOctrees.getTargets(Enum2.Team.Player, vector3, p)

	for _, target in ipairs(targets) do
		target:Damage(damage)
	end
end

local function handleStuns(vector3: Vector3, clusterExplosionRadius, stunTime)
	local teammates = TeamOctrees.getTeammates(Enum2.Team.Player, vector3, clusterExplosionRadius)

	for _, teammate in teammates do
		if teammate.Type ~= "Units" then
			teammate:Stun(stunTime)
		end
	end
end

local function cluster(p)
	for _, goal in p.Context.ClusterData do
		local v = {
			start = p.Context.position,
			goal = goal,
			dtMultiplier = 7,
			gravity = -1,
			velocity = 3
		}

		local v2 = ItemDrop.GetTimeToDestinationWithGV(v.start, v.goal, v.gravity, v.velocity) / v.dtMultiplier

		TimescaleUtilities.Delay(v2, function()
			handleDamage(goal, p.Context.BombData.ClusterExplosionRadius, p.Context.BombData.Damage)

			handleStuns(goal, p.Context.BombData.ClusterExplosionRadius, p.Context.BombData.StunTime)
		end)
	end
end

local function bomb(p, start: Vector3)
	local v = {
		start = start,
		goal = p.Context.position,
		dtMultiplier = 6,
		gravity = -2,
		velocity = 0
	}

	local v2 = ItemDrop.GetTimeToDestinationWithGV(v.start, v.goal, v.gravity, v.velocity) / v.dtMultiplier

	TimescaleUtilities.Delay(v2, function()
		cluster(p)
		handleDamage(p.Context.position, p.Context.BombData.ExplosionRadius, p.Context.BombData.Damage)
	end)
end

local function airStrike(p) -- 1 equivalent call inferred from this helper
	return (TypedPromise.new(function(callback, _, callback2)
		local v = CatRom.new(p.Context.positionData)

		local v2 = v:SolveLength() / p.Context.duration

		local v3 = p.Context.started

		local v4 = false

		local total = 0
		local heartbeatConnection = nil
		heartbeatConnection = RunService.Heartbeat:Connect(function()
			total += (workspace:GetServerTimeNow() - v3) * GameState.TimeScale

			if total / v2 > 1 then
				v:Destroy()
				heartbeatConnection:Disconnect()
				callback()
			else
				local v5 = total / v2

				if p.Context.bombDropTime <= v5 and not v4 then
					bomb(p, v:SolveUniformPosition(v5))
					v4 = true
				end

				v3 = workspace:GetServerTimeNow()
			end
		end)

		callback2(function()
			v:Destroy()
			heartbeatConnection:Disconnect()
		end)
	end))
end

local Controller = {}

function Controller.CreateContext(state)
	local v = CFrame.new(state.position, state.position - state.direction * Vector3.new(1, 0, 1)) * CFrame.new(0, 15, 0)

	local v2 = state.position + Vector3.new(0, 15, 0)

	local v3 = v * CFrame.new(0, 30, 120) * CFrame.new(130, 0, 30)

	local v4 = CFrame.new(v2, v3.Position) * CFrame.Angles(
		-0.03490658503988659,
		-0.17453292519943295,
		0.3490658503988659
	)

	local v5 = v * CFrame.new(0, 30, -120)

	local v6 = CFrame.new(v5.Position, v4.Position) * CFrame.Angles(
		-0.08726646259971647,
		-0.3490658503988659,
		0.7853981633974483
	)

	local v7 = CFrame.new(v3.Position, v4.Position) * CFrame.Angles(
		-0.10471975511965978,
		3.141592653589793,
		0.5235987755982988
	)

	state.duration = 90

	state.ClusterData = {}

	for _ = 1, 6 do
		local v8 = state.position + Vector3.new(math.random(-12, 12), 0, math.random(-12, 12))
		table.insert(state.ClusterData, v8)
	end

	state.positionData = { v6, v4, v7 }

	state.BombData = {
		Amount = 6,
		Radius = 9.5,
		ExplosionRadius = 14,
		ClusterExplosionRadius = 6,
		StunTime = 3,
		Damage = 100
	}

	state.bombDropTime = 0.28
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback)
		airStrike(p):andThen(function() -- inferred equivalent call
			callback()
		end)
	end)
end

return Controller