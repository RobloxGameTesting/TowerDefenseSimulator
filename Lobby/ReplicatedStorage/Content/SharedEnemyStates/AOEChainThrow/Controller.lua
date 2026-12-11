local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()

return function(p, data)
	local name = p or data.Name or "AOEChainThrow"
	return {
		name = name,
		onEnter = function(object)
			object._maidCleanUpAOE = Maid.new()

			local allTargetsWithinRange = object:FindAllTargetsWithinRange(object.Position, data.Range, data.MinRange)

			object._uids = {}
			local v = {}

			for _, v2 in allTargetsWithinRange do
				if v2.Type == "Towers" and not table.find(v, v2) then
					table.insert(v, v2)
				end

				if #v >= data.ChainedTargets then
					break
				end
			end

			if #v < data.ChainedTargets then
				return { object }
			end

			local v2 = {}

			for i = 1, #v do
				table.insert(
					v2,
					v[i].Position + random:NextUnitVector() * data.RandomOffsetMultiplier * Vector3.new(1, 0, 1)
				)
			end

			local function throw(p2) -- 1 equivalent call inferred from this helper
				local guid = HttpService:GenerateGUID(false)
				table.insert(object._uids, guid)

				local projectileData = data.ProjectileData
				TimescaleUtilities.Delay(projectileData.LaunchDelay, function()
					local v3 = ItemDrop.GetTimeToDestinationWithGV(
						object.Position + data.OriginOffset,
						p2,
						projectileData.Gravity,
						projectileData.Velocity
					) / projectileData.DtMultiplier

					TimescaleUtilities.Delay(v3, function()
						local function updateTargets()
							local allTargetsWithinRange2 = object:FindAllTargetsWithinRange(p2, data.RangeDebuff)
							local uids = {}

							for _, v4 in allTargetsWithinRange2 do
								if v4.Type ~= "Towers" then
									continue
								end

								table.insert(uids, v4.UID)

								if v4.StatusEffects:has(Enum2.StatusEffect.Scared) then
									continue
								end

								local chainDuration = data.ChainDuration

								v4.StatusEffects:apply(Enum2.StatusEffect.Scared, `{object.UID}:{p}`, chainDuration, {
									Value = data.RangeDebuff
								})
							end

							object.Replicator:Set(guid, uids)
						end

						updateTargets()

						local thread = task.spawn(function()
							while true do
								TimescaleUtilities.Wait(1)
								updateTargets()
							end
						end)

						object._maidCleanUpAOE:Mark(function()
							task.cancel(thread)
						end)

						TimescaleUtilities.Delay(data.ChainDuration, function()
							object._maidCleanUpAOE:Sweep()
						end)
					end)
				end)
			end

			local total = Vector3.new(0, 0, 0)

			for i = 1, #v2 do
				total += v2[i]
			end

			object:Face(total / #v2)

			for i = 1, #v2 do
				throw(v2[i]) -- inferred equivalent call
			end

			object:ReplicateAction("ChangeState", name, v2, object._uids)

			return { object }
		end,
		onLeave = function(p2)
			for _, uid in p2._uids do
				p2.Replicator:Set(uid, nil)
			end
		end
	}
end