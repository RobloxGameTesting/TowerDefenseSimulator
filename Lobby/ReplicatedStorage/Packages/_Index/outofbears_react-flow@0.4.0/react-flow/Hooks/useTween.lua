local Tween = require(script.Parent.Parent.Animations.Types.Tween)
local React = require(script.Parent.Parent.React)

local useMemo = React.useMemo
local useEffect = React.useEffect
local useBinding = React.useBinding

local function useTween(p)
	local v, v2 = useBinding(p.start)

	local v3 = useMemo(function()
		local tween = Tween.new(p)

		return {
			tween = tween,
			start = function(data, flag: boolean?)
				assert(typeof(data) == "table", "useTween expects a table of properties")

				tween.props.info = data.info or tween.props.info
				tween.props.start = data.start or v:getValue()
				tween.props.target = data.target or tween.props.target
				tween.props.startImmediate = data.startImmediate or tween.props.startImmediate
				tween.props.delay = data.delay or tween.props.delay
				tween:Play(data.start or v:getValue(), flag)
			end,
			stop = function()
				tween:Stop()
			end
		}
	end, {})

	useEffect(function()
		return function()
			v3.stop()
		end
	end, {})

	v3.tween:SetListener(v2)

	return v, v3.start, v3.stop
end

return useTween