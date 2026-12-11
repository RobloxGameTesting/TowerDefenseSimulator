local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
require(ReplicatedStorage.Client.Modules.StateManager)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local spr = require(ReplicatedStorage.Shared.Modules.spr)

return function(p, data)
	local aoeMoveDelay = data.AOEMoveDelay or 0.25
	local aoeMoveSpeed = data.AOEMoveSpeed

	return {
		name = p or data.Name or "AOERainAttack",
		onEnter = function(p2, vector3: Vector3, vector3_2: Vector3, p3: number?)
			local time = ServerTicks.getTime()
			local v = p3 or time + aoeMoveDelay
			local v2 = math.max(time - v, 0)

			if aoeMoveSpeed <= v2 then
				return { p2 }
			end

			local v3 = vector3 + vector3_2 * data.AOEDirectionRange

			local function getCurrentPosition() -- 1 equivalent call inferred from this helper
				return vector3:Lerp(
					v3,
					(TweenService:GetValue(
						not (aoeMoveSpeed > 0) and 1 or math.clamp(v2 / aoeMoveSpeed, 0, 1),
						Enum.EasingStyle.Quad,
						Enum.EasingDirection.InOut
					))
				)
			end

			local clone = ReplicatedStorage.Assets.Effects.Client.Circle:Clone()
			clone.SurfaceGui.Frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			clone.SurfaceGui.Frame.UIStroke.Color = Color3.fromRGB(255, 44, 44)
			clone.Size = Vector3.new(0, 0, 0)
			spr.target(clone, 0.6, 4, {
				Size = Vector3.new(data.AOERadius * 2, 0, data.AOERadius * 2)
			})

			clone.CFrame = CFrame.new(getCurrentPosition())

			local clone2 = ReplicatedStorage.Assets.DirectionArrow:Clone()
			clone2.CFrame = CFrame.new(clone.Position, clone.Position + vector3_2) * CFrame.new(0, 0, -data.AOERadius * 1.25) * CFrame.Angles(0, 3.141592653589793, 0)

			clone2.Parent = clone

			local renderSteppedConnection = nil
			renderSteppedConnection = RunService.RenderStepped:Connect(function()
				if not clone.Parent then
					renderSteppedConnection:Disconnect()
					return
				end

				v2 = math.max(ServerTicks.getTime() - v, 0)
				clone.Position = getCurrentPosition() -- inferred equivalent call
				clone2.CFrame = CFrame.new(clone.Position, clone.Position + vector3_2) * CFrame.new(0, 0, -data.AOERadius * 1.25) * CFrame.Angles(0, 3.141592653589793, 0)

				if aoeMoveSpeed <= v2 then
					renderSteppedConnection:Disconnect()
				end
			end)

			clone.Parent = workspace.Trash
			TimescaleUtilities.CleanUp(clone, math.max(v - time, 0) + math.max(aoeMoveSpeed - v2, 0))

			return { p2 }
		end,
		onLeave = function(_) end
	}
end