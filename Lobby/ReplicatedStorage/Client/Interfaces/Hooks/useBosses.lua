local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharmUtil = require(ReplicatedStorage.Shared.Modules.CharmUtil)
local ClientAtoms = require(ReplicatedStorage.Shared.Modules.ClientAtoms)
local React = require(ReplicatedStorage.Shared.UI.React)
local useAtom = require(script.Parent.useAtom)
local useCurrentTeam = require(ReplicatedStorage.Client.Interfaces.Hooks.useCurrentTeam)

local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

local function useBosses()
	local v = useCurrentTeam()
	local v2 = useAtom(ClientAtoms.bosses)

	local state, setState = useState({})
	local v3 = useRef(state)
	v3.current = state

	useEffect(function()
		return CharmUtil.watch(ClientAtoms.enemyReplicators, function(items)
			local current = v3.current

			for k, item in items do
				if item.Modifiers:Get("Boss") and item.Team ~= v then
					current = CharmUtil.set(current, k, item)
				end
			end

			for k, _ in v3.current do
				if not items[k] then
					current = CharmUtil.deleteKey(current, k)
				end
			end

			if current ~= v3.current then
				setState(current)
				v3.current = current
			end
		end)
	end, { v, v2 })

	return state
end

return useBosses