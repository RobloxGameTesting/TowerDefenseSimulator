local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function useDebounce(p: number, callback)
	local ref = React.useRef(tick() - p)

	return React.useCallback(function()
		if p <= tick() - ref.current then
			ref.current = tick()

			return callback()
		end

		return nil
	end, { p, callback })
end

return useDebounce