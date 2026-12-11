local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

return function(p, propertyName: string, p2)
	local useState = React.useState
	p2 = p.current and p.current[propertyName] or p2
	local state, setState = useState(p2)

	React.useEffect(function()
		local current = p.current
		local connection

		if current then
			connection = current:GetPropertyChangedSignal(propertyName):Connect(function()
				setState(current[propertyName])
			end)
			setState(current[propertyName])
		else
			connection = nil
		end

		return function()
			if connection then
				connection:Disconnect()
			end
		end
	end, { p.current, propertyName })

	return state
end