local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)

local random = Random.new()

local v = { "12877745093", "104373329184787" }

local function init(p, _, _)
	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			local count = 0
			local descendants = {}

			for _, descendant in object.Model:GetDescendants() do
				if descendant:IsA("MeshPart") then
					count += 1
					table.insert(descendants, descendant)
				end

				if descendant:IsA("Motor6D") then
					p.modifyInstance(descendant, {
						C0 = descendant.C0 * CFrame.Angles(0, math.rad((math.random(-180, 180))), 0)
					})
				end
			end

			object:ScaleBy((random:NextNumber(0.8, 2)))

			for _ = 1, math.random(2, (math.max(count - 3, 0))) do
				local v2 = math.random(1, #descendants)
				local part = descendants[v2]

				if not part then
					continue
				end

				if part:IsA("MeshPart") then
					p.modifyInstance(part, {
						TextureID = `rbxassetid://{v[math.random(1, #v)]}`
					})
				end

				table.remove(descendants, v2)
			end

			return object
		end
	))
end

return {
	displayName = "April fools 2025",
	description = "N/A",
	icon = 9153315715,
	onEnableClient = init
}