local Dependencies = require(script.Parent.Parent.Dependencies)
local reactFlow = Dependencies.get("ReactFlow")
local react = Dependencies.get("React")

local DialogTextRevealUtil = require(script.Parent.DialogTextRevealUtil)

local useEffect = react.useEffect
local useMemo = react.useMemo
local useRef = react.useRef
local useState = react.useState

return function(object, data)
	local active = data.active
	local revealInterval = data.revealInterval or 0.018
	local onShow = data.onShow or function() end
	local onHide = data.onHide or function() end
	local speaker = data.speaker

	local v, v2 = react.useBinding("")
	local state, setState = useState(object:getValue())
	local v3 = useRef(nil)
	local v4 = useRef("")
	local v5 = useMemo(function()
		return Random.new()
	end, {})

	local function cancelRevealThread() -- 2 equivalent calls inferred from this helper
		if v3.current ~= nil then
			task.cancel(v3.current)
			v3.current = nil
		end
	end

	reactFlow.useBindings(function(current: string)
		setState(current)

		if active and current ~= "" and current == v4.current then
			onShow()
			return
		end

		cancelRevealThread() -- inferred equivalent call

		if active and current ~= "" then
			v4.current = current
			local splitGraphemes = DialogTextRevealUtil.splitGraphemes(current)
			local count = #splitGraphemes
			v2("")
			onShow()

			v3.current = task.spawn(function()
				for i = 1, count do
					v2(DialogTextRevealUtil.substringByGraphemes(current, i))
					DialogTextRevealUtil.playDialogBlip(v5, splitGraphemes[i], speaker)
					task.wait(revealInterval)
				end

				v3.current = nil
			end)
		else
			v4.current = not active and "" or current
			v2(current)

			if active and current ~= "" then
				onShow()
			else
				onHide()
			end
		end
	end, { object }, { active, speaker })

	useEffect(function()
		return function()
			cancelRevealThread() -- inferred equivalent call
		end
	end, {})

	return v, state
end