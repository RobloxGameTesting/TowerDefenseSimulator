local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurseVotedFor = require(ReplicatedStorage.Client.Interfaces.Game.Components.CurseVotedFor)
local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local channel = NewNetwork.Channel("Shrines")

local function getPopupName(p) -- 1 equivalent call inferred from this helper
	local displayName = p.displayName or p.name

	if typeof(displayName) == "string" and displayName ~= "" then
		return displayName
	end

	return "Shrine"
end

local function getPopupDescription(p) -- 1 equivalent call inferred from this helper
	local description = p.description

	if typeof(description) == "string" and description ~= "" then
		return description
	end

	return nil
end

local function render(props)
	props.setDisplayOrder(999999999)
	props.setIgnoreGuiInset(true)
	props.setZIndexBehavior(Enum.ZIndexBehavior.Global)

	local state, setState = useState(nil)
	local v = useRef(0)
	local v2 = useRef(false)

	useEffect(function()
		v2.current = true

		local v3 = channel:onEvent("Activated", function(_, _, p)
			if typeof(p) ~= "table" then
				return
			end

			v.current += 1

			local current = v.current
			local v3 = {
				colors = p.colors,
				description = getPopupDescription(p), -- inferred equivalent call
				enabled = true,
				name = getPopupName(p), -- inferred equivalent call
				version = current
			}

			setState(v3)

			task.delay(3.5, function()
				if not v2.current or v.current ~= current then
					return
				end

				setState({
					colors = v3.colors,
					description = v3.description,
					enabled = false,
					name = v3.name,
					version = current
				})

				task.delay(0.64, function()
					if not v2.current or v.current ~= current then
						return
					end

					setState(nil)
				end)
			end)
		end)

		return function()
			v2.current = false

			if v3 then
				v3()
			end
		end
	end, {})

	if state then
		return createElement(CurseVotedFor, {
			colors = state.colors,
			description = state.description,
			enabled = state.enabled == true,
			index = 1,
			modifier = state.name,
			shrine = true
		})
	end

	return nil
end

return render