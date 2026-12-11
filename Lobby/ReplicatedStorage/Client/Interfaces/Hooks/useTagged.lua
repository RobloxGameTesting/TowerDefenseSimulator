local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local useEffect = React.useEffect
local useState = React.useState
local useRef = React.useRef

return function(tag: string)
	local function getTaggedInstances()
		return CollectionService:GetTagged(tag)
	end

	local state, setState = useState(getTaggedInstances)

	useEffect(function()
		local function onInstanceAdded(_)
			setState(getTaggedInstances)
		end

		local function onInstanceRemoved(_)
			setState(getTaggedInstances)
		end

		local connection = CollectionService:GetInstanceAddedSignal(tag):Connect(onInstanceAdded)
		local connection2 = CollectionService:GetInstanceRemovedSignal(tag):Connect(onInstanceRemoved)

		setState(getTaggedInstances)
		return function()
			connection:Disconnect()
			connection2:Disconnect()
		end
	end, { tag })

	local v = useRef({ map = {}, next = 1 })

	for i = 1, #state do
		local v2 = state[i]

		if v.current.map[v2] ~= nil then
			continue
		end

		v.current.map[v2] = v.current.next
		v.current.next += 1
	end

	useEffect(function()
		local set = {}

		for i = 1, #state do
			set[state[i]] = true
		end

		for k in v.current.map do
			if not set[k] then
				v.current.map[k] = nil
			end
		end
	end, { state })

	return state
end