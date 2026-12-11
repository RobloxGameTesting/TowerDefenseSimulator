local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local SettingsController = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local signal, v = Charm.signal({})
local flag = false

local SettingsStore = {}
SettingsStore.getState = signal

local function copySettings(p) -- 1 equivalent call inferred from this helper
	if p then
		return (tbl.deepClone(p))
	end

	return {}
end

function SettingsStore.getGameSettings()
	return signal().Game or {}
end

function SettingsStore.getUserSettings()
	return signal().User or {}
end

function SettingsStore.getGameSetting(p: string, p2)
	local v2 = SettingsStore.getGameSettings()[p]
	return if v2 == nil then p2 else v2
end

function SettingsStore.update(p: string, p2: string, p3)
	local v2 = signal()
	local clone = tbl.deepClone(v2)
	local v3 = clone[p]

	if not v3 then
		v3 = {}
		clone[p] = v3
	end

	if v3[p2] == p3 and typeof(p3) ~= "table" then
		return
	end

	if typeof(p3) == "table" then
		p3 = tbl.deepClone(p3)
	end

	v3[p2] = p3
	v(clone)
end

function SettingsStore.set(p: string, p2)
	local v2 = signal()
	local v3 = copySettings(p2) -- inferred equivalent call

	if v2[p] and tbl.deepCompare(v2[p], v3) then
		return
	end

	v(tbl.merge({}, v2, { [p] = v3 }))
end

function SettingsStore.setGameSetting(p: string, p2)
	SettingsController.Game:Set(p, p2)
end

function SettingsStore.start()
	if flag then
		return
	end

	flag = true

	for k, v2 in { Game = SettingsController.Game, User = SettingsController.User } do
		SettingsStore.set(k, v2:GetAll() or {})

		v2.Updated:Connect(function(p: string, p2)
			SettingsStore.update(k, p, p2)
		end)
	end
end

SettingsStore.start()

return SettingsStore