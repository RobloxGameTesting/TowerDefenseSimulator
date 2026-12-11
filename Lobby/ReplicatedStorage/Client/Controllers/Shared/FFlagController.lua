local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AttributeSerializer = require(ReplicatedStorage.Shared.Modules.AttributeSerializer)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local set = {}
local channel = NewNetwork.Channel("fflags")

local FFlagController = {}
FFlagController._data = {}
FFlagController._loaded = false
FFlagController.Updated = Signal.new()

function FFlagController._awaitLoaded()
	if FFlagController._promise then
		FFlagController._promise:await()
	end
end

function FFlagController._update(p)
	if tbl.deepCompare(FFlagController._data, p) then
		return
	end

	local clone = tbl.deepClone(p)
	FFlagController._data = clone
	FFlagController.Updated:Fire(clone)
end

local function requestLoadedFlag(p: string) -- 2 equivalent calls inferred from this helper
	if FFlagController._data[p] == nil and not set[p] then
		set[p] = true
		task.spawn(function()
			channel:fireServer("ask", p)
		end)
	end
end

function FFlagController.request(p: string)
	task.spawn(function()
		FFlagController._awaitLoaded()
		requestLoadedFlag(p) -- inferred equivalent call
	end)
end

function FFlagController.resolve(p: string)
	FFlagController._awaitLoaded()
	requestLoadedFlag(p) -- inferred equivalent call
	return FFlagController._data[p]
end

function FFlagController.get(p: string, p2)
	if AttributeSerializer.Sanitize(p) ~= p then
		error(`FFlagController.get: Invalid characters in flag key '{p}'`)
	end

	return function()
		local resolved = FFlagController.resolve(p)
		return if resolved == nil then p2 else resolved
	end
end

FFlagController._resolve = nil
FFlagController._promise = Promise.new(function(resolve)
	FFlagController._resolve = resolve
end)

local changedConnection = nil
TagReplicator.hook("PlayerFFlags", function(_, p)
	if changedConnection then
		changedConnection:Disconnect()
		changedConnection = nil
	end

	FFlagController._update(p.State or {})
	FFlagController._resolve()
	changedConnection = p.Changed:Connect(function()
		FFlagController._update(p.State or {})
	end)
end)

return FFlagController