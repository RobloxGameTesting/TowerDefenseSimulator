local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local BarricadeClass = require(script.BarricadeClass)
require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local PlayerService = require(ServerStorage.Server.Services.Shared.PlayerService)
local TimescaleUtilities = require(ReplicatedStorage.Shared.Modules.TimescaleUtilities)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local v = {}
local v2 = 0
local v3 = nil

local function stepBarricades() -- 1 equivalent call inferred from this helper
	for _, v4 in pairs(v) do
		v4:step()
	end
end

local function addBarricade(p) -- 1 equivalent call inferred from this helper
	v2 += 1
	v[p] = p

	if v3 == nil then
		v3 = TypedPromise.new(function(callback, _, callback2)
			callback2(function()
				v3 = nil
			end)

			while v2 > 0 do
				stepBarricades() -- inferred equivalent call
				TimescaleUtilities.Wait(0.1)
			end

			v3 = nil
			callback()
		end)
	end
end

local function removeBarricade(instance) -- 2 equivalent calls inferred from this helper
	instance:Destroy()
	v2 -= 1
	v[instance] = nil
end

local Controller = {}

function Controller.CreateContext(p)
	p.health = 1000
	p.maxHealth = 1000
	p.radius = 1.25
end

function Controller.OnUse(p)
	local context = p.Context

	return TypedPromise.new(function(callback, _, callback2)
		local entity = PlayerService.GetEntityFromPlayer(p.Executor)
		local v4 = BarricadeClass.new(p, {
			health = context.health,
			maxHealth = context.maxHealth,
			position = context.position,
			radius = context.radius,
			owner = entity,
			spawnrate = 3
		})
		addBarricade(v4) -- inferred equivalent call
		v4.onDeath:Connect(function()
			removeBarricade(v4) -- inferred equivalent call
			callback()
		end)
		callback2(function()
			removeBarricade(v4) -- inferred equivalent call
		end)
	end)
end

return Controller