local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Damage = require(ServerStorage.Server.Modules.Damage)
local GlobalBusService = require(ServerStorage.Server.Services.Shared.GlobalBusService)
local Player = require(ServerStorage.Server.Modules.Player)
local Sift = require(ReplicatedStorage.Packages.Sift)
local TimerClass = require(ReplicatedStorage.Shared.Modules.TimerClass)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local UnitService = require(ServerStorage.Server.Services.Game.UnitService)

local units = {
	{ name = "Skeleton", weight = 70, limit = nil, level = 0 },
	{ name = "Sword Skeleton", weight = 20, limit = 5, level = 2 },
	{ name = "Skeleton Knight", weight = 5, limit = 1, level = 3 },
	{ name = "Giant Skeleton", weight = 2, limit = 1, level = 3 },
	{ name = "Hallow Guard", weight = 2, limit = 1, level = 4 },
	{ name = "Executioner Skeleton", weight = 1, limit = 1, level = 4 }
}

local function selectRandomUnit()
	local v = {}
	local total = 0
	local v2 = ""

	for _, v3 in Sift.Array.copyDeep(units) do
		table.insert(v, v3)
	end

	for _, v3 in v do
		if v3.level <= 4 then
			total += v3.weight
		end
	end

	local integer = Random.new():NextInteger(1, total)

	for _, v3 in ipairs(v) do
		if not (v3.level <= 4) then
			continue
		end

		if integer <= v3.weight then
			v2 = v3.name
			break
		end

		integer -= v3.weight
	end

	return v2 == "" and "Skeleton" or v2
end

local Controller = {}

function Controller.CreateContext(p)
	if not p.Duration then
		p.Duration = 10
	end

	p.units = units
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, callback2, callback3)
		local context = p.Context

		local playerByUserId = Players:GetPlayerByUserId(context.playerId)
		local owner = playerByUserId and Player.GetEntityFromPlayer(playerByUserId)

		if not owner then
			callback2("Invalid player")
			return
		end

		p.Replicator:Set("TimeLeft", context.Duration)

		local v = GlobalBusService.Connect("kill_enemy", function(_, _, _, p2)
			if p2 == Damage.INDIRECT_KILL then
				return
			end

			local name = selectRandomUnit()
			UnitService.CreateNewUnit({ name = name, owner = owner })
		end)
		local function cleanUp() -- 2 equivalent calls inferred from this helper
			v()
		end

		local necromancersTomeTimer = TimerClass.new("NecromancersTomeTimer", context.Duration, nil, nil, true)
		necromancersTomeTimer.OnFinish:Connect(function()
			cleanUp() -- inferred equivalent call
			callback()
		end)
		necromancersTomeTimer.OnSecond:Connect(function()
			local timeLeft = necromancersTomeTimer:GetTimeLeft()
			p.Replicator:Set("TimeLeft", timeLeft)
		end)
		callback3(function()
			cleanUp() -- inferred equivalent call
			necromancersTomeTimer:Destroy()
		end)
	end)
end

return Controller