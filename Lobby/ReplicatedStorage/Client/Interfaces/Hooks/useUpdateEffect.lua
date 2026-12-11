local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)

return function(callback, options)
	local ref = React.useRef(false)

	React.useEffect(function()
		if ref.current then
			return callback()
		end

		ref.current = true
	end, options or {})
end