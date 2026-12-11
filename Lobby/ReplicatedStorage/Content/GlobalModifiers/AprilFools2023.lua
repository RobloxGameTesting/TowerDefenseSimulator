local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)

local descendants = {}
local descendants2 = {}
local descendants3 = {}
local v = { descendants, descendants2 }
local v2 = { "AnimationId", "SoundId" }
local flag = false
local v3 = { "rbxassetid://7676225854", "rbxassetid://7295042642" }

local function cache()
	if flag then
		return
	end

	local assets

	if RunService:IsServer() then
		assets = ServerStorage:WaitForChild("Assets")
	else
		assets = ReplicatedStorage:WaitForChild("Assets")
	end

	local v4

	if RunService:IsServer() then
		v4 = { assets:WaitForChild("Enemies"), assets:WaitForChild("Troops") }
	else
		v4 = { assets:WaitForChild("NewEnemies"), assets:WaitForChild("Troops") }
	end

	for _, folder in v4 do
		for _, descendant in folder:GetDescendants() do
			if descendant:IsA("Animation") then
				table.insert(descendants, descendant)
			elseif descendant:IsA("Sound") then
				table.insert(descendants2, descendant)
			elseif descendant:IsA("Decal") then
				table.insert(descendants3, descendant)
			end
		end
	end

	flag = true
end

local random = Random.new()

local function randomize(p, _, _)
	cache()

	for k, v4 in v do
		local clone = table.clone(v4)
		local v5 = v2[k]

		for k2, v6 in clone do
			local integer = random:NextInteger(1, #clone)
			local v7 = clone[integer]

			p.modifyInstance(v6, { [v5] = v7[v5] })

			p.modifyInstance(v7, { [v5] = v6[v5] })

			table.remove(clone, k2)
			table.remove(clone, integer)
		end
	end

	for _, v4 in descendants3 do
		p.modifyInstance(v4, {
			Texture = v3[random:NextInteger(1, #v3)]
		})
	end
end

return {
	displayName = "April fools 2022",
	description = "Randomizes everything.",
	icon = 9153315715,
	rewardMultiplier = 0.5,
	onEnableClient = randomize,
	onEnableServer = randomize
}