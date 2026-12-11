local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

return function(p, p2: string, callback, options)
	React.useEffect(function()
		local current = p.current
		local connection

		if current then
			connection = current[p2]:Connect(callback)
		else
			connection = nil
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, {
		p,
		p.current,
		p2,
		callback,
		unpack(options or {})
	})
end