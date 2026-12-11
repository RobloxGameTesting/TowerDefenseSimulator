local parent = script.Parent.Parent
require(parent.PubTypes)
local logWarn = require(parent.Logging.logWarn)
require(parent.Instances.isAccessible)

local function onDestroy(p, callback, ...)
	if p.instance == nil then
		logWarn("onDestroyNilRef")
		callback(...)
		return function() end
	else
		local destroyingConnection = nil
		local v = false

		local function disconnect() -- 1 equivalent call inferred from this helper
			if not v then
				v = true
				destroyingConnection:Disconnect()
			end
		end

		local v2 = table.pack(...)
		destroyingConnection = p.instance.Destroying:Connect(function()
			callback(table.unpack(v2, 1, v2.n))
			disconnect() -- inferred equivalent call
		end)

		return disconnect
	end
end

return onDestroy