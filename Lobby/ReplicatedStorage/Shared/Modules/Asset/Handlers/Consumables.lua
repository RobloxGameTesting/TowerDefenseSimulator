local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Content = require(ReplicatedStorage.Shared.Modules.Content)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local isServer = RunService:IsServer()
local isRunning = RunService:IsRunning()

local values = {}
local content = Content("Consumables")
local value = workspace.Type.Value

local function normalizeName(value2: string) -- 2 equivalent calls inferred from this helper
	return (value2:lower():gsub("%s", ""))
end

local function resolveConsumable(childName: string)
	local child = content:FindFirstChild(childName)

	if child then
		return child
	end

	local name = normalizeName(childName) -- inferred equivalent call

	for _, child2 in content:GetChildren() do
		if normalizeName(child2.Name) == name then -- inferred equivalent call
			return child2
		end
	end

	return content:WaitForChild(childName, 5)
end

return function(name)
	local v = values[name]

	if v then
		return v
	end

	local module = nil
	local module2 = nil

	local consumable = resolveConsumable(name)

	assert(consumable, `Consumable "{name}" does not exist in the Consumables folder.`)

	assert(consumable:IsA("Folder"), `Consumable "${name}" is not a folder.`)

	local Data = require(consumable:WaitForChild("Data"))

	if value ~= "Lobby" and isRunning then
		if isServer then
			local child = ServerStorage:WaitForChild("Animators"):WaitForChild("Consumables"):FindFirstChild(consumable.Name)
			module2 = child and require(child)
		else
			local animator = consumable:FindFirstChild("Animator")
			module = animator and require(animator)
		end
	end

	local merged = tbl.merge({ Name = name, Controller = module2, Animator = module }, Data)

	values[name] = merged
	return merged
end