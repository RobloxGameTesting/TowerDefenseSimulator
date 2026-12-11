local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

return {
	displayName = "Classic Oof",
	description = "Classic roblox styled oofs.",
	icon = 269363975,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				p2.OnDestroy:Connect(function()
					local parent = Create("Attachment", {
						WorldPosition = p2.Model:GetPivot().Position,
						Parent = workspace.Terrain
					})

					local create = Create("Sound", {
						SoundId = "rbxassetid://17564423313",
						Volume = 0.2,
						PlaybackSpeed = 1 * GameState.TimeScale,
						Parent = parent
					})

					create.Ended:Connect(function()
						parent:Destroy()
					end)
					create:Play()
				end)

				return p2
			end
		))
	end
}