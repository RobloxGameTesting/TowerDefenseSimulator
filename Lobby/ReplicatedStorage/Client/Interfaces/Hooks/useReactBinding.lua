local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)

return function(callback)
	local ref = React.useRef(nil)

	if ref.current == nil then
		if typeof(callback) == "function" then
			callback = callback()
		end

		ref.current = true
	else
		callback = nil
	end

	return React.useBinding(callback)
end