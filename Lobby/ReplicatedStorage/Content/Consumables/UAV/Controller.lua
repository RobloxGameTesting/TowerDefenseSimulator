local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

require(ReplicatedStorage.Shared.Types.ConsumableTypes)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local TowerService = require(ServerStorage.Server.Services.Game.TowerService)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)

local function applyBuff(object, duration: number)
	local has = object.StatusEffects:has(Enum2.StatusEffect.HiddenDetection)
	local has2 = object.StatusEffects:has(Enum2.StatusEffect.FlyingDetection)

	local bySource = object.StatusEffects:hasBySource(Enum2.StatusEffect.RangeBuff, "UAV Range Buff")

	if not has then
		object.StatusEffects:apply(Enum2.StatusEffect.HiddenDetection, "UAV", duration)
	end

	if not has2 then
		object.StatusEffects:apply(Enum2.StatusEffect.FlyingDetection, "UAV", duration)
	end

	local v = {}

	if not has then
		table.insert(v, {
			Type = "Hidden",
			Name = "UAV Hidden Buff",
			Stackable = false,
			Value = 100,
			Duration = duration
		})
	end

	if not bySource then
		table.insert(v, {
			Type = "Range",
			Name = "UAV Range Buff",
			Stackable = false,
			Value = 30,
			Duration = duration
		})
	end

	for _, v2 in v do
		object:Buff(v2)
	end

	return function()
		if not has then
			object.StatusEffects:removeBySource(Enum2.StatusEffect.HiddenDetection, "UAV")
		end

		if not has2 then
			object.StatusEffects:removeBySource(Enum2.StatusEffect.FlyingDetection, "UAV")
		end

		for _, v2 in v do
			object:CancelBuff(v2)
		end
	end
end

local Controller = {}

function Controller.CreateContext(p)
	p.duration = 30
end

function Controller.OnUse(p)
	return TypedPromise.new(function(callback, _, callback2)
		local _context = p.Context

		local steppedConnection = nil

		local v = {}
		local v2 = 30

		local function cancelBuff()
			if steppedConnection.Connected then
				steppedConnection:Disconnect()
			end

			local v3 = v
			v = {}

			for _, v4 in v3 do
				v4()
			end
		end

		steppedConnection = RunService.Stepped:Connect(function(_, dt: number)
			v2 -= dt * GameState.TimeScale

			for _, v3 in TowerService.GetAllTowers() do
				if not v[v3] then
					v[v3] = applyBuff(v3, v2)
				end
			end

			if v2 <= 0 then
				cancelBuff()
				callback()
			end
		end)

		callback2(cancelBuff)
	end)
end

return Controller