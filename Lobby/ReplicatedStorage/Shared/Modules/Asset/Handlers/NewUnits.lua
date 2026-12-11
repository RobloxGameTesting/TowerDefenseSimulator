local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Content = require(ReplicatedStorage.Shared.Modules.Content)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local UnitStatResolver = require(ReplicatedStorage.Shared.Modules.UnitStatResolver)
local content = Content("Unit")

local isClient = RunService:IsClient()
local isRunning = RunService:IsRunning()

local v = {}

local function resolveUnit(childName: string, p: string?)
	local child = content:FindFirstChild(childName)
	local v2 = child and child:FindFirstChild("Stats")

	if not v2 then
		return
	end

	v2 = GameState.GameMode == "PVP" and child and child:FindFirstChild("Stats-PVP") or v2

	v2 = p and child and child:FindFirstChild(`Stats-{p}`) or v2

	local Animator = nil
	local controller = nil
	local module = require(v2)
	local newStats = nil

	assert(module.Default, "Default stats are required")

	if workspace.Type.Value ~= "Lobby" then
		if isClient then
			Animator = isRunning and require(child:FindFirstChild("Animator")) or {}
		elseif isRunning then
			controller = require(ServerStorage.Animators:WaitForChild("Units"):WaitForChild(childName))
		else
			controller = {}
		end
	end

	if module.Default.Defaults then
		newStats = {}

		for k, v3 in pairs(module) do
			newStats[k] = {
				Defaults = v3.Defaults,
				Upgrades = UnitStatResolver.prepareUpgrades(v3.Defaults or {}, v3.Upgrades)
			}
		end
	end

	return {
		Icon = Icons.Units[childName] or "rbxassetid://13333189485",
		Stats = module,
		NewStats = newStats,
		Animator = Animator,
		Controller = controller
	}
end

return function(p: string, _: string?)
	local v2 = v[p]

	if not v2 then
		v2 = resolveUnit(p)
		v[p] = v2
	end

	return v2
end