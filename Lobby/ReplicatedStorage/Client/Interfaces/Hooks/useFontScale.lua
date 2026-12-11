local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local useMemo = React.useMemo
local useEffect = React.useEffect
local useState = React.useState

local function useFontScale(data)
	local v = useMemo(function()
		return {
			scale = data.scale or 1,
			size = data.size or 16,
			axis = data.axis or "Y",
			max = math.min(data.max or 100, 100),
			min = data.min or 0,
			ref = data.ref
		}
	end, { data })

	local size = v.size
	local scale = v.scale
	local axis = v.axis
	local min = v.min
	local max = v.max

	local ref = v.ref
	local state

	if ref == nil then
		local v2 = useViewportSize()

		state = useMemo(function()
			local v3 = v2.X / 1920
			local v4 = v2.Y / 1080

			if axis == "X" then
				return v3
			elseif axis == "Y" then
				return v4
			end

			return (math.min(v3, v4))
		end, { v2, axis })
	else
		local setState
		state, setState = useState(1)

		useEffect(function()
			local current = ref and ref.current

			if not current then
				return
			end

			local function fn() -- 1 equivalent call inferred from this helper
				if not current then
					return
				end

				local absoluteSize = current.AbsoluteSize

				local v2 = absoluteSize.X / 1920
				local v3 = absoluteSize.Y / 1080

				if axis == "X" then
					v3 = v2
				elseif axis ~= "Y" then
					v3 = math.min(v2, v3)
				end

				setState(v3 * 4)
			end

			local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(fn)
			fn() -- inferred equivalent call
			return function()
				absoluteSizeChangedConnection:Disconnect()
			end
		end, { ref })
	end

	return useMemo(function()
		return (math.round((math.clamp(size * state * scale, v.min, v.max))))
	end, { size, scale, state, min, max })
end

return useFontScale