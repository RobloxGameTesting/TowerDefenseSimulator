local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Shared.Types.PromiseTypes)
local React = require(ReplicatedStorage.Shared.UI.React)

return function(callback, p)
	React.useEffect(function()
		local v = callback()

		return function()
			v:cancel()
		end
	end, p)
end