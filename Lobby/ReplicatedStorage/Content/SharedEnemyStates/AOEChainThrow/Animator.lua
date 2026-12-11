local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ItemDrop = require(ReplicatedStorage.Shared.Modules.ItemDrop)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

return function(p, data)
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.Size = Vector3.new(1, 1, 1)

	return {
		name = p or data.Name or "AOEChainThrow",
		onEnter = function(object, list, list2)
			object._chainMaid = Maid.new()
			object.Maid:Mark(object._chainMaid)
			local total = Vector3.new(0, 0, 0)

			for i = 1, #list do
				total += list[i]
			end

			object:Face(total / #list)

			local function throw(position, p2) -- 1 equivalent call inferred from this helper
				local position2 = object.Model.PrimaryPart.Position
				local projectileData = data.ProjectileData

				TimescaleUtilities.Delay(projectileData.LaunchDelay, function()
					local clone = part:Clone()
					clone.CFrame = CFrame.new(position2)
					clone.Parent = workspace
					ItemDrop.Drop(
						position2,
						position,
						clone,
						projectileData.DtMultiplier,
						projectileData.Gravity,
						projectileData.Velocity,
						projectileData.RotationFunction
					):andThen(function()
						local clone2 = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
						clone2.SurfaceGui.Frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
						clone2.SurfaceGui.Frame.UIStroke.Color = Color3.fromRGB(255, 44, 44)
						clone2.Size = Vector3.new(0, 0, 0)
						spr.target(clone2, 0.6, 4, {
							Size = Vector3.new(data.RangeDebuff * 2, 0, data.RangeDebuff * 2)
						})

						clone2.CFrame = CFrame.new(position)

						clone2.Parent = workspace

						local thread = task.spawn(function()
							while true do
								local v = object.Replicator:Get(p2)

								if v then
									warn("TOWERS FOR:", p2, v)
								end

								TimescaleUtilities.Wait(1)
							end
						end)

						object._chainMaid:Mark(clone2)
						object._chainMaid:Mark(function()
							task.cancel(thread)
						end)

						clone:Destroy()

						TimescaleUtilities.Delay(data.ChainDuration, function()
							warn("removed")
							object._chainMaid:Sweep()
						end)
					end)
				end)
			end

			for i = 1, #list do
				if list[i] and list2[i] then
					throw(list[i], list2[i]) -- inferred equivalent call
				end
			end

			return { object }
		end,
		onLeave = function(_) end
	}
end