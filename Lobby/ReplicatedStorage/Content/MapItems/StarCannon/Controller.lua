local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local EnemyService = require(ServerStorage.Server.Services.Game.EnemyService)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemPickupService = require(ServerStorage.Server.Services.Game.ItemPickupService)
require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local function StarCannonInitialize(instance, data)
	local v = { replicator = nil, onShoot = Signal.new(), onFire = Signal.new() }

	function v.Destroy(_) end

	function v.Activate(_)
		v.replicator:Set("Enabled", true)
	end

	function v.Reset(_)
		v.replicator:Set("Batteries", 0)
		v.replicator:Set("Enabled", false)
	end

	function v:TogglePrompt(enabled)
		instance.Prompt.ProximityPrompt.Enabled = enabled
	end

	function v.Initialize(object)
		v._lastTick = 0
		v._randomTime = math.random(data.RandomSpawnTimes.Min, data.RandomSpawnTimes.Max)

		instance.Prompt.ProximityPrompt.Triggered:Connect(function(player)
			if v.replicator:Get("Batteries") < data.MaxBatteries then
				return
			end

			if v.replicator:Get("Batteries") >= data.MaxBatteries then
				v.replicator:Set("Batteries", 0)
				v:TogglePrompt(false)
			end

			if GameState.Replicator:Get("LordExoActive") then
				v.onFire:Fire(player)
				object:ReplicateAction("Shoot", nil)
				TimescaleUtilities.Delay(1.1, function()
					v.onShoot:Fire(player)
				end)
			else
				local v2 = 0
				local v3 = nil

				for _, v4 in EnemyService.GetEnemies() do
					if not (v2 < v4.Health) then
						continue
					end

					v2 = v4.Health
					v3 = v4
				end

				if v3 then
					print("Firing at ", v3.Name)
					object:ReplicateAction(
						"Shoot",
						(v3:PredictMovement(v3, instance:GetPivot().Position, 999, 1.1, false))
					)
					TimescaleUtilities.Delay(1.1, function()
						v3:Damage(data.Damage, Enum2.DamageType.Explosion)
					end)
				end
			end
		end)
	end

	function v.Step(_, p)
		if v.replicator:Get("Enabled") then
			v._lastTick += p

			if v._lastTick >= v._randomTime and v.replicator:Get("Batteries") < data.MaxBatteries then
				v._lastTick = 0
				v._randomTime = math.random(data.RandomSpawnTimes.Min, data.RandomSpawnTimes.Max)
				ItemPickupService.new(
					Enum2.ItemPickupType.StarBattery,
					workspace.Map.BatterySpawns:GetChildren()[math.random(1, #workspace.Map.BatterySpawns:GetChildren())].Position,
					nil,
					1,
					nil,
					nil,
					nil,
					true
				).Collected:Once(function()
					v.replicator:Set("Batteries", (math.clamp(v.replicator:Get("Batteries") + 1, 0, data.MaxBatteries)))

					if v.replicator:Get("Batteries") >= data.MaxBatteries then
						instance.Prompt.ProximityPrompt.Enabled = true
					end
				end)
			end
		end
	end

	return v
end

return { new = StarCannonInitialize }