local SpringValue = require(script.Parent.Parent.Utility.SpringValue)
require(script.Parent.Parent.Animations.Types.Spring)

local React = require(script.Parent.Parent.React)
local useBinding = React.useBinding
local useMemo = React.useMemo
local useEffect = React.useEffect

local function useSpring(data)
	local v, v2 = useBinding(data.start)
	local v3 = useMemo(function()
		local spring = SpringValue.new(data.start, data.speed, data.damper)

		return {
			spring = spring,
			start = function(data2, flag: boolean?)
				assert(typeof(data2) == "table", "useSpring expects a table of properties")

				spring:SetImmediate(flag)

				if data2.delay then
					spring:SetDelay(data2.delay)
				end

				if data2.target then
					spring:SetGoal(data2.target)
				end

				if data2.start then
					spring:SetValue(data2.start)
				end

				if data2.force then
					spring:Impulse(data2.force)
				end

				if data2.damper then
					spring:SetDamper(data2.damper)
				end

				if data2.speed then
					spring:SetSpeed(data2.speed)
				end

				if (data2.target or data2.start or data2.force) and not spring:Playing() then
					spring:Run()
				end
			end,
			stop = function()
				if spring:Playing() then
					spring:Stop()
				end
			end
		}
	end, {})

	useEffect(function()
		local spring = v3.spring

		return function()
			spring:Stop()
		end
	end, {})

	v3.spring:SetUpdater(v2)

	return v, v3.start, v3.stop
end

return useSpring