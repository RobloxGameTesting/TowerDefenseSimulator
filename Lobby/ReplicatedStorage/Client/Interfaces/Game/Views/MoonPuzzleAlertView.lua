local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MoonPuzzleAlert = require(ReplicatedStorage.Client.Interfaces.Game.Components.MoonPuzzleAlert)
local React = require(ReplicatedStorage.Shared.UI.React)
local TagReplicator = require(ReplicatedStorage.Client.Modules.TagReplicator)
local useMediaQuery = require(ReplicatedStorage.Client.Interfaces.Hooks.useMediaQuery)
local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local createElement = React.createElement
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local function MoonAlert(p)
	local current = useReplicatedState(p.replicator, "AlertCount", 0)
	local state, setState = useState(0)

	local v = useRef(nil)

	if v.current == nil then
		v.current = current
	end

	local onHidden = useCallback(function()
		setState(current)
	end, { current })

	if current <= math.max(v.current, state) then
		return nil
	end

	return createElement(MoonPuzzleAlert, {
		key = tostring(current),
		position = UDim2.new(0.5, 0, 2.2, 10),
		size = UDim2.fromScale(4, 4),
		onHidden = onHidden
	})
end

local function render()
	local state, setState = useState({})

	useEffect(function()
		local function onAdded(trackedReplicator) -- 1 equivalent call inferred from this helper
			setState(function(list)
				if table.find(list, trackedReplicator) then
					return list
				end

				local clone = table.clone(list)
				table.insert(clone, trackedReplicator)
				return clone
			end)
		end

		for _, v in CollectionService:GetTagged("MapItem") do
			local trackedReplicator = TagReplicator.getTrackedReplicator(v)

			if trackedReplicator and trackedReplicator:Get("Name") == "MoonPhases" then
				onAdded(trackedReplicator) -- inferred equivalent call
			end
		end

		return TagReplicator.getChangedReplicators("MoonPhases", onAdded, function(p)
			setState(function(list)
				local index = table.find(list, p)

				if not index then
					return list
				end

				local clone = table.clone(list)
				table.remove(clone, index)
				return clone
			end)
		end)
	end, {})

	local v = useMediaQuery("large", true)

	local children = {}

	for k, replicator in state do
		children[`MoonPhases{k}`] = createElement(MoonAlert, { replicator = replicator })
	end

	return createElement("Frame", {
		Size = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = v:map(function(p)
			if p then
				return (UDim2.new(0.5, 0, 0, -16))
			end

			return (UDim2.new(0.5, 0, 0, -36))
		end)
	}, {
		sizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(600, 600) }),
		aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 10.66666 }),
		alerts = createElement(React.Fragment, nil, children)
	})
end

return function(p)
	p.setDisplayOrder(5)

	return createElement(render)
end