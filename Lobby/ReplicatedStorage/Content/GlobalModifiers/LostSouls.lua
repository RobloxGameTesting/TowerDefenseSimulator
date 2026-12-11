local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local Workspace = game:GetService("Workspace")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local random = Random.new()

return {
	displayName = "Lost Souls",
	description = "The game just got harder.",
	icon = 11417699882,
	onEnableServer = function(data, _, callback)
		local SessionsService = require(ServerStorage.Server.Services.Shared.SessionsService)

		data.task(task.spawn(function()
			data.middleware(LegacyMiddleware:Hook(
				LegacyMiddleware.HookType.SpawnEnemy,
				LegacyMiddleware.Boundedness.Outbound,
				function(_, state)
					state.Defense += 20
					state.MaxDefense += 20

					state.Replicator:Set("Defense", state.Defense)
					state.Replicator:Set("MaxDefense", state.MaxDefense)

					return state
				end
			))
			data.middleware(LegacyMiddleware:Hook(
				LegacyMiddleware.HookType.EnemyRequestSpawn,
				LegacyMiddleware.Boundedness.Inbound,
				function(_, p)
					local clone = table.clone(p)

					clone.Amount = math.clamp(math.floor(p.Amount * 1.5), 1, 1e999)

					return clone
				end
			))
			data.middleware(LegacyMiddleware:Hook(
				Enum2.HookType.OnGameRewarded,
				LegacyMiddleware.Boundedness.Outbound,
				function(_, p)
					if not p.Badges then
						p.Badges = {}
					end

					table.insert(p.Badges, 2129234540)
					return p
				end
			))

			data.makeInstance("ColorCorrectionEffect", {
				Tags = { "DONT_TOUCH" },
				Saturation = -1,
				Parent = Lighting
			})

			data.modifyInstance(Workspace.Music, { Value = "Lost Souls" })

			local function fn(_, _, p)
				return "Lost Souls", p
			end

			for _, part in workspace:WaitForChild("Map"):GetDescendants() do
				if not part:IsA("BasePart") then
					continue
				end

				local modifyInstance = data.modifyInstance
				local color

				if random:NextInteger(0, 1) == 1 then
					color = Color3.fromRGB(255, 255, 255)
				else
					color = Color3.fromRGB(0, 0, 0)
				end

				modifyInstance(part, { Color = color })
			end

			local v = { "Scout", "Minigunner", "Shotgunner", "Commander" }

			local function checkPlayer(p)
				data.promise(SessionsService.WaitPromise(p):andThen(function(p2)
					local troops = p2.Data.Equipped.Troops

					for _, v2 in pairs(v) do
						if not table.find(troops, v2) and GameState.GameMode ~= "Sandbox" then
							return callback()
						end
					end

					data.middleware(LegacyMiddleware:Hook(
						Enum2.HookType.OnWaveMusicCreated,
						LegacyMiddleware.Boundedness.Outbound,
						fn,
						nil,
						1,
						LegacyMiddleware.MiddlewarePriority.Replace
					))
				end):catch(warn))
			end

			data.connect(Players.PlayerAdded, checkPlayer)

			for _, v2 in ipairs(Players:GetPlayers()) do
				checkPlayer(v2)
			end
		end))
	end
}