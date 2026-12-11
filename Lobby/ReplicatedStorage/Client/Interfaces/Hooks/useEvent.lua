local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect

local v = { "Connect", "connect", "On", "on" }
local v2 = { "Destroy", "destroy", "Disconnect", "disconnect" }

local function connect(value, p)
	if typeof(value) == "RBXScriptSignal" then
		return value:Connect(p)
	end

	if type(value) == "table" then
		for _, v3 in v do
			if type(value[v3]) == "function" then
				return value[v3](value, p)
			end
		end
	end

	error("Invalid signal object.", 3)
end

local function createDisconnect(connection) -- 1 equivalent call inferred from this helper
	return function()
		if connection == nil then
			return
		end

		if typeof(connection) == "RBXScriptConnection" then
			connection:Disconnect()
			return
		end

		for _, v3 in v2 do
			if type(connection[v3]) == "function" then
				connection[v3](connection)
				return
			end
		end

		error("Invalid connection object.", 4)
	end
end

local function useEvent(p, p2, p3, callback)
	return useEffect(function()
		if not p or callback and not callback() then
			return
		end

		return createDisconnect(connect(p, p2)) -- inferred equivalent call
	end, p3)
end

return useEvent