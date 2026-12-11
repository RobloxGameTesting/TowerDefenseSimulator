local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TweenService = require(ReplicatedStorage.Client.Modules.TweenService)
local Rain = { map = nil, _connection = nil }

function Rain.start(_)
	Rain.map.Rain.Effect.Enabled = true

	TweenService:Create(Rain.map.Cloud, TweenInfo.new(5), { Transparency = 0 }):Play()

	Rain._connection = RunService.Heartbeat:Connect(function(dt)
		local v = dt * GameState.TimeScale
		Rain.map.Cloud.CFrame *= CFrame.Angles(0, math.rad(40 * v), 0)
	end)
end

function Rain.rewind(_)
	Rain.map.Rain.Effect.Enabled = false
	Rain._connection:Disconnect()
	TweenService:Create(Rain.map.Cloud, TweenInfo.new(2), { Transparency = 1 }):Play()
end

return Rain