local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect

local v = { "Connect", "connect", "on" }
local v2 = { "Destroy", "destroy", "Disconnect", "disconnect" }

local v3 = {}
local v4 = {}

local function getConnectionMethod(value)
	if typeof(value) == "RBXScriptSignal" then
		return "Connect"
	end

	if typeof(value) == "table" then
		for _, v5 in v do
			if type(value[v5]) == "function" then
				return v5
			end
		end
	end

	error("Invalid signal object.", 3)
end

local function connectEvent(p, p2)
	local v5 = v3[p]

	if not v5 then
		local connectionMethod = getConnectionMethod(p)

		v5 = {}
		v3[p] = v5
		v4[p] = p[connectionMethod](p, function(...)
			for k in v5 do
				k(...)
			end
		end)
	end

	v5[p2] = true

	return function()
		v5[p2] = nil

		if next(v5) ~= nil then
			return
		end

		local connection = v4[p]

		if connection == nil then
			return
		end

		v4[p] = nil

		if typeof(connection) == "RBXScriptConnection" then
			connection:Disconnect()
			return
		end

		for _, v6 in v2 do
			if type(connection[v6]) == "function" then
				connection[v6](connection)
				return
			end
		end

		error("Invalid connection object.", 4)
	end
end

local function usePooledEvent(p, p2, p3, callback)
	return useEffect(function()
		if callback and not callback() then
			return
		end

		return connectEvent(p, p2)
	end, p3)
end

return usePooledEvent