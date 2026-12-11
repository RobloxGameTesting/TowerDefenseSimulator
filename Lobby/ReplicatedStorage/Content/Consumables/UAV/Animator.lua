local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local uav = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Effects"):WaitForChild("Client"):WaitForChild("UAV")

return {
	OnUse = function(p)
		return TypedPromise.new(function(callback, _, callback2)
			local context = p.Context

			local steppedConnection = nil
			local v = math.max(0, workspace:GetServerTimeNow() - context.started)

			local clone = uav:Clone()

			local create = Create("Sound", {
				SoundId = "rbxassetid://17446794228",
				Volume = 0.5,
				Looped = true
			})

			create.Parent = clone.PrimaryPart
			create:Play()

			clone.Parent = workspace.Terrain

			steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
				v += dt * GameState.TimeScale

				if v >= context.duration then
					steppedConnection:Disconnect()
					clone:Destroy()

					callback()
				else
					clone.PropellarBase.Propeller.C0 = CFrame.Angles(0, 0, v * 90)

					clone:PivotTo(CFrame.Angles(0, v * 0.5, 0) * CFrame.new(0, 20, 0) * CFrame.new(0, 0, -40) * CFrame.Angles(2.007128639793479, 0, -1.5707963267948966))
				end
			end)

			callback2(function()
				if steppedConnection.Connected then
					steppedConnection:Disconnect()
					clone:Destroy()
				end
			end)
		end)
	end
}