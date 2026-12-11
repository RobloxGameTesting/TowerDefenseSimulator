local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local function useTraceUpdate(current2)
	local ref = React.useRef(current2)

	React.useEffect(function()
		local current3 = current2
		local current = ref.current
		local v = {}

		for k, v2 in current3 do
			if current[k] ~= v2 then
				v[k] = v2
			end
		end

		if next(v) ~= nil then
			print("Changed props:", v)
		end

		ref.current = current3
	end)
end

return useTraceUpdate