local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local v = {
	Duration = 3,
	Damage = 0,
	DefenseMelt = 20,
	CanFreeze = true,
	MaxSlow = 70,
	FreezeTime = 3,
	SlowPercent = 35,
	TickRate = 0.1
}

local function getGroundRay(position: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Map") }

	local raycastResult = workspace:Raycast(position, Vector3.new(0, -100, 0), raycastParams)

	return if raycastResult then raycastResult.Position else nil
end

local function getPositions(p)
	local v2 = CFrame.new(p.position, p.position - p.direction * Vector3.new(1, 0, 1)) * CFrame.new(0, 15, 0)

	local v3 = p.position + Vector3.new(0, 15, 0)

	local v4 = v2 * CFrame.new(0, 30, 120) * CFrame.new(130, 0, 30)

	local v5 = CFrame.new(v3, v4.Position) * CFrame.Angles(
		-0.03490658503988659,
		-0.17453292519943295,
		0.3490658503988659
	)

	local v6 = v2 * CFrame.new(0, 30, -120)

	return {
		CFrame.new(v6.Position, v5.Position) * CFrame.Angles(
			-0.08726646259971647,
			-0.3490658503988659,
			0.7853981633974483
		),
		v5,
		CFrame.new(v4.Position, v5.Position) * CFrame.Angles(
			-0.10471975511965978,
			3.141592653589793,
			0.5235987755982988
		)
	}
end

local function getBombs(p)
	local _, v2, _ = CFrame.lookAt(Vector3.new(0, 0, 0), p.direction).Rotation:ToOrientation()

	local v3 = CFrame.new(p.position) * CFrame.Angles(0, v2, 0)

	local integer = Random.new():NextInteger(3, 5)
	local halfInteger = integer / 2

	local v4 = 1.815 - 0.1 * integer / 2 - 0.1
	local bombs = {}

	for i = -halfInteger, halfInteger do
		local v5 = i + halfInteger
		local v6 = v3 * CFrame.new(0, 0, i * 2.5)

		local position = (v6 + Vector3.new(0, 10, 0)).Position
		local endPosition = getGroundRay(position) or v6.Position

		local startsAt = v4 + 0.1 * (integer - v5)
		local number = Random.new():NextNumber(4, 6)

		tbl.insert(bombs, {
			startPosition = position,
			endPosition = endPosition,
			radius = number,
			startsAt = startsAt,
			elapsed = 0,
			tick = 0
		})
	end

	return bombs
end

local Module = {}

function Module.CreateContext(p)
	p.airstrikeDuration = 3.63
	p.airstrikePositions = getPositions(p)
	p.bombs = getBombs(p)
	p.bombDuration = 15
	p.bombDropTime = 1
	p.bombHeight = 10
end

function Module.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local context = p.Context
		local clone = tbl.deepClone(context.bombs)

		local steppedConnection = nil
		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			local v2 = dt * GameState.TimeScale

			local targetSet = {}
			local flag = false

			for i = #clone, 1, -1 do
				local v3 = clone[i]
				flag = true

				v3.startsAt -= v2

				if v3.startsAt > 0 then
					continue
				end

				v3.tick += v2
				v3.elapsed += v2

				if v3.elapsed > 15 then
					tbl.remove(clone, i)
				else
					local v4 = v3.tick > 0.1
					local targets = TeamOctrees.getTargets(Enum2.Team.Player, v3.endPosition, v3.radius)

					for _, target in targets do
						if
							targetSet[target]
							or target.StatusEffects:has(Enum2.StatusEffect.FireImmune)
							or target.Spawned == false
						then
							continue
						end

						target:ApplyDebuff(Enum2.DebuffType.Frost, v.Duration, v)

						if v4 then
							targetSet[target] = true
						end
					end

					if v4 then
						v3.tick = 0
					end
				end
			end

			if flag then
				return
			end

			print("completed")

			steppedConnection:Disconnect()
			callback()
		end)

		callback2(function()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end
		end)
	end)
end

return Module