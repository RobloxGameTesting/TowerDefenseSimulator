local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
require(ReplicatedStorage.Client.Modules.StateManager)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)

return function(p, data)
	local name = p or data.Name or "AOERainAttack"
	local aoeMoveDelay = data.AOEMoveDelay or 0.25
	return {
		name = name,
		onEnter = function(object)
			local enemyFindRandomTarget = object:EnemyFindRandomTarget(data.Range)

			if not enemyFindRandomTarget then
				return { object }
			end

			local position = enemyFindRandomTarget.Position
			object:Stop()
			object:Face(position)

			local part = Instance.new("Part")
			part.Anchored = true
			part.CanCollide = false
			part.Transparency = 0
			part.Material = Enum.Material.Neon
			part.Color = Color3.fromRGB(255, 0, 0)
			part.Size = Vector3.new(1, 1, 1)
			part.CFrame = CFrame.new(position)

			local allTargetsWithinRange = object:FindAllTargetsWithinRange(object.Position, data.Range)

			local total = Vector3.new()

			for _, v in allTargetsWithinRange do
				if v ~= enemyFindRandomTarget then
					total += (v.Position - position).Unit
				end
			end

			local v = total.Unit * Vector3.new(1, 0, 1)
			local v2 = position + v * data.AOEDirectionRange

			object:Delay(aoeMoveDelay, function()
				local vector3Value = Instance.new("Vector3Value")
				vector3Value.Value = position

				TweenService:Create(
					vector3Value,
					TweenInfo.new(data.AOEMoveSpeed, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
					{ Value = v2 }
				):Play()

				local v3 = {}

				vector3Value.Changed:Connect(function()
					local value = vector3Value.Value

					local allTargetsWithinRange2 = object:FindAllTargetsWithinRange(value, data.AOERadius)
					local v4 = {}

					for _, v5 in allTargetsWithinRange2 do
						if table.find(v3, v5) then
							continue
						end

						table.insert(v3, v5)
						table.insert(v4, v5)
					end

					part.CFrame = CFrame.new(value)
					object:damageTargets(v4, data.AOEUnitDamage, data.AOEStunDuration)
				end)

				object:Delay(data.AOEMoveSpeed, function()
					vector3Value:Destroy()
				end)
			end)

			object:ReplicateAction("ChangeState", name, position, v, ServerTicks.getTime() + aoeMoveDelay)

			object:Wait(data.Rest or 1)

			return { object }
		end,
		onLeave = function(_) end
	}
end