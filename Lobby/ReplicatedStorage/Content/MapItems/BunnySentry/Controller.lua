local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local CashAwardService = require(ServerStorage.Server.Services.Game.CashAwardService)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local function BunnyInitialize(instance, data)
	local v = {
		Destroy = function(self)
			self:ResetState()
		end,
		GetRange = function(_)
			return data.Range
		end,
		ResetState = function(self)
			self.replicator:Set("State", "Reset")
			warn("reseted")
		end,
		Initialize = function(p)
			warn("BunnyInitialize")

			p.canCheck = false

			TimescaleUtilities.Delay(1, function()
				p.canCheck = true
			end)

			p.replicator:Set("State", "Normal")
			p.position = instance:GetPivot().Position
			p.team = Enum2.Team.Player
			p.targetingMode = data.TargetingMode
		end,
		LaunchAttack = function(object, p)
			object.sacrificing = true
			object.dead = true

			local v = {
				startPosition = object.position,
				endPosition = p - Vector3.new(0, 1.5, 0),
				velocity = 30,
				gravity = -14,
				dtMultiplier = 3
			}

			local v2 = ItemDrop.GetTimeToDestinationWithGV(v.startPosition, v.endPosition, v.gravity, v.velocity) / v.dtMultiplier

			object:ReplicateAction("LaunchAttack", v)

			local v3 = TimescaleUtilities.DelayPromise(v2)

			TimescaleUtilities.Delay(v2 + 0.1, function()
				object.replicator:Set("State", "Death")
			end)

			return v3
		end
	}

	local difficulty = GameState.Difficulty

	function v.Step(object, _)
		if not object.canCheck then
			return
		end

		if object.sacrificing then
			object:ResetTarget()
			return
		end

		local target = object:FindTarget()

		if target and target:IsAlive() then
			target:Damage(data.Damage, Enum2.DamageType.Normal)

			if not target:IsAlive() then
				local playerCount = PlayerService.GetPlayerCount()

				for _, v2 in PlayerService.GetPlayers() do
					local v3 = target.Stats.Reward[difficulty] or data.DefaultCashReward
					local v4

					if data.SplitAmount then
						v4 = math.floor(v3 / playerCount)
					else
						v4 = target.Stats.Reward[difficulty]
					end

					CashAwardService.AwardCashFromNPC(target, v2, v4)
				end
			end
		else
			object:ResetTarget()
		end

		TimescaleUtilities.Wait(data.Cooldown)
	end

	return v
end

return { new = BunnyInitialize }