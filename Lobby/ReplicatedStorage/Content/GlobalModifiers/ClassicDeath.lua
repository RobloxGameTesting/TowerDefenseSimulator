local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)

local random = Random.new()

return {
	displayName = "Retro Deaths",
	description = "Classic roblox styled deaths.",
	icon = 269363975,
	onEnableClient = function(p, _, _)
		p.middleware(LegacyMiddleware:Hook(
			LegacyMiddleware.HookType.SpawnEnemy,
			LegacyMiddleware.Boundedness.Outbound,
			function(_, p2)
				p2.OnDestroy:Connect(function()
					local Projectile = require(ReplicatedStorage.Shared.Modules.Projectile)

					local position = p2.Model:GetPivot().Position
					local clone = p2.Model:Clone()
					clone.Parent = workspace
					clone:BreakJoints()

					for _, part in ipairs(clone:GetChildren()) do
						if not (part:IsA("BasePart") and part.Transparency < 1) then
							continue
						end

						local v = part.Position - position
						part.Anchored = true
						part.CanQuery = false
						part.CanCollide = false
						part.CanTouch = false

						part.CollisionGroup = "Players"

						local total = 0
						local number = random:NextNumber()

						Projectile:throwWithPhysics({
							start = part.Position,
							velocity = v * random:NextNumber(10, 20),
							gravity = -Vector3.new(0, 30, 0),
							asset = part,
							include = {
								workspace:FindFirstChild("Map"),
								workspace:FindFirstChild("Ground"),
								workspace:FindFirstChild("Cliff")
							},
							rotation = function(vector3: Vector3)
								total += 0.1 * vector3.Magnitude / 10
								return CFrame.Angles(number + total, number + total, 0)
							end
						}):andThen(function()
							part.CanCollide = true
							part.Anchored = false
						end):catch(function() end)
					end

					TimescaleUtilities.CleanUp(clone, 5)
				end)

				return p2
			end
		))
	end
}