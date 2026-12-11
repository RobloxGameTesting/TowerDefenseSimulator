local React = require(script.Parent.Parent.React)
local ReactUtil = require(script.Parent.Parent.Utility.ReactUtil)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local memo = React.memo
local cloneElement = React.cloneElement

local function TransitionFragment(p)
	local children = p.children or {}
	local state, setState = useState({})

	useEffect(function()
		setState(function(p2)
			local clone = table.clone(p2)
			local flag = false

			for k, child in children do
				local v = ReactUtil.updateReactChild(child)

				if clone[k] == nil then
					local element = cloneElement(v, {
						entering = true,
						exiting = false,
						onEnterComplete = function()
							setState(function(p3)
								local clone2 = table.clone(p3)
								local v2 = clone2[k]

								if v2 then
									clone2[k] = cloneElement(v2, { entering = false })
								end

								return clone2
							end)
						end,
						onExitComplete = function() end
					})

					clone[k] = ReactUtil.updateReactChild(element)
					flag = true
				elseif clone[k] ~= v then
					clone[k] = v
					flag = true
				end
			end

			for k, v in clone do
				if children[k] ~= nil or v == nil or v.props and v.props.exiting then
					continue
				end

				local element = cloneElement(v, {
					entering = false,
					exiting = true,
					onEnterComplete = function() end,
					onExitComplete = function()
						setState(function(p3)
							local clone2 = table.clone(p3)
							clone2[k] = nil

							return clone2
						end)
					end
				})

				clone[k] = ReactUtil.updateReactChild(element)
				flag = true
			end

			return if flag then clone else p2
		end)
	end, { children })

	return createElement(React.Fragment, {}, state)
end

return memo(TransitionFragment)