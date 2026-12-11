local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Charm = require(ReplicatedStorage.Packages.Charm)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)
local TypedPromise = require(ReplicatedStorage.Shared.Modules.TypedPromise)
local channel = Network.Channel("Session")

local isRunning = RunService:IsRunning()
local isStudio = RunService:IsStudio()

local class = {}
local v = {}

class.__index = class

local function output(...) end

function class.new(name: string)
	local self = setmetatable({
		_name = name,
		_download = nil,
		_data = Charm.atom(nil),
		Updated = Signal.new()
	}, class)

	output("[CACHE] Initialized... " .. name)

	return self
end

function class:GetValue()
	return self._data()
end

function class:Get()
	local data = self._data()

	if data then
		return TypedPromise.resolve(data)
	end

	return self:Download()
end

function class:Download(flag: boolean?)
	if not isRunning then
		return TypedPromise.resolve()
	end

	if self._download then
		return self._download
	end

	local name = self._name
	local data = self._data()

	local download = TypedPromise.new(function(callback, callback2, callback3)
		local flag2 = false

		callback3(function()
			flag2 = true
		end)

		while true do
			output(`[CACHE] Downloading... {name}`)

			local v2 = channel:InvokeServer("Search", name)

			if flag2 then
				break
			end

			if self._data() ~= data then
				callback2("Cache was updated during download")
				break
			end

			if v2 then
				self:Update(v2)

				output(`[CACHE] Finalized... {name}`)

				callback(v2)
				break
			end

			output(`[CACHE] Error... {name}`)
			task.wait(1)

			if flag2 then
				break
			end

			output(`[CACHE] Retrying ... {name}`)

			if flag == false or flag2 then
				callback2("Failed to download or was cancelled")
				break
			end
		end
	end)

	download:finally(function()
		if self._download == download then
			self._download = nil
		end
	end)

	self._download = download
	return download
end

function class:Update(p)
	local data = self._data()
	self._data(p)

	output(`[CACHE] Updated... {self._name}`)
	self.Updated:Fire(p, data)
end

channel:On("Update", function(p: string, p2)
	local v2 = v[p]

	if not v2 then
		output("[CACHE] Remote update... " .. p .. " (not found)")

		return
	end

	output("[CACHE] Remote update... " .. p)
	v2:Update(p2)
end)

return function(p: string)
	local v2 = v[p]

	if not v2 then
		v2 = class.new(p)
		v[p] = v2
	end

	return v2
end