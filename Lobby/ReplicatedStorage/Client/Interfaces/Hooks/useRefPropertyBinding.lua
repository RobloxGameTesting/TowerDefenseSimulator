local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local useReactBinding = require(script.Parent.useReactBinding)

return function(p, propertyName: string, p2)
	p2 = p.current and p.current[propertyName] or p2
	local v, v2 = useReactBinding(p2)

	React.useEffect(function()
		local current = p.current
		local connection

		if current then
			connection = current:GetPropertyChangedSignal(propertyName):Connect(function()
				v2(current[propertyName])
			end)
			v2(current[propertyName])
		else
			connection = nil
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { p.current, propertyName })

	return v
end