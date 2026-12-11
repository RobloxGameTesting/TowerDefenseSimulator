local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Events = require(ReplicatedStorage.Shared.Data.Events)

local React = require(ReplicatedStorage.Shared.UI.React)
local useRef = React.useRef
local useEffect = React.useEffect

return function(p: string)
	local v, v2 = useRef(Events.isActive(p))

	useEffect(function()
		if v then
			return
		end

		local startedConnection = nil
		startedConnection = Events.Started:Connect(function(p2)
			if p ~= p2 then
				return
			end

			startedConnection:Disconnect()
			v2(true)
		end)
	end, {})

	return v
end