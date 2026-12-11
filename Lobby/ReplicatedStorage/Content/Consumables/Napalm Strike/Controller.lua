local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TeamOctrees = require(ReplicatedStorage.Shared.Modules.TeamOctrees)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local function getGroundRay(position: Vector3)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include
	raycastParams.FilterDescendantsInstances = { workspace:WaitForChild("Map") }

	local raycastResult = workspace:Raycast(position, Vector3.new(0, -100, 0), raycastParams)

	return if raycastResult then raycastResult.Position else nil
end

local function getPositions(p)
	local v = CFrame.new(p.position, p.position - p.direction * Vector3.new(1, 0, 1)) * CFrame.new(0, 15, 0)

	local v2 = p.position + Vector3.new(0, 15, 0)

	local v3 = v * CFrame.new(0, 30, 120) * CFrame.new(130, 0, 30)

	local v4 = CFrame.new(v2, v3.Position) * CFrame.Angles(
		-0.03490658503988659,
		-0.17453292519943295,
		0.3490658503988659
	)

	local v5 = v * CFrame.new(0, 30, -120)

	return {
		CFrame.new(v5.Position, v4.Position) * CFrame.Angles(
			-0.08726646259971647,
			-0.3490658503988659,
			0.7853981633974483
		),
		v4,
		CFrame.new(v3.Position, v4.Position) * CFrame.Angles(
			-0.10471975511965978,
			3.141592653589793,
			0.5235987755982988
		)
	}
end

local function getBombs(p)
	local _, v, _ = CFrame.lookAt(Vector3.new(0, 0, 0), p.direction).Rotation:ToOrientation()

	local v2 = CFrame.new(p.position) * CFrame.Angles(0, v, 0)

	local integer = Random.new():NextInteger(3, 5)
	local halfInteger = integer / 2

	local v3 = 1.815 - 0.1 * integer / 2 - 0.1
	local bombs = {}

	for i = -halfInteger, halfInteger do
		local v4 = i + halfInteger
		local v5 = v2 * CFrame.new(0, 0, i * 2.5)

		local position = (v5 + Vector3.new(0, 10, 0)).Position
		local endPosition = getGroundRay(position) or v5.Position

		local startsAt = v3 + 0.1 * (integer - v4)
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

local Controller = {}

function Controller.CreateContext(p)
	p.airstrikeDuration = 3.63
	p.airstrikePositions = getPositions(p)
	p.bombs = getBombs(p)
	p.bombDuration = 15
	p.bombDropTime = 1
	p.bombHeight = 10
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local context = p.Context
		local clone = tbl.deepClone(context.bombs)

		local steppedConnection = nil
		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			local v = dt * GameState.TimeScale

			local targetSet = {}
			local flag = false

			for i = #clone, 1, -1 do
				local v2 = clone[i]
				flag = true

				v2.startsAt -= v

				if v2.startsAt > 0 then
					continue
				end

				v2.tick += v
				v2.elapsed += v

				if v2.elapsed > 15 then
					tbl.remove(clone, i)
				else
					local v3 = v2.tick > 0.25
					local targets = TeamOctrees.getTargets(Enum2.Team.Player, v2.endPosition, v2.radius)

					for _, target in targets do
						if
							target.Type == "Towers"
							or (targetSet[target] or target.StatusEffects:has(Enum2.StatusEffect.FireImmune))
							or target.Spawned == false
						then
							continue
						end

						target:ApplyDebuff(Enum2.DebuffType.Burn, 10, {
							BurnTickRate = 0.75,
							BurnDamage = 4,
							DefenseMelt = 15,
							EnemyBuff = 0,
							Tower = nil
						})

						if v3 then
							targetSet[target] = true
						end
					end

					if v3 then
						v2.tick = 0
					end
				end
			end

			if flag then
				for k in targetSet do
					k:Damage(8, Enum2.DamageType.Energy)
				end
			else
				print("completed")

				steppedConnection:Disconnect()
				callback()
			end
		end)

		callback2(function()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end
		end)
	end)
end

return Controller