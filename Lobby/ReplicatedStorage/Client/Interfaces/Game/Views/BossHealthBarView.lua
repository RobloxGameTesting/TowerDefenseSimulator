local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BossMarkers = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewEnemyHealth.BossMarkers)
local NewEnemyHealth = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewEnemyHealth)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local useBosses = require(ReplicatedStorage.Client.Interfaces.Hooks.useBosses)
local useReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorValue)

local createElement = React.createElement
local useEffect = React.useEffect
local DynamicList = ReactFlow.DynamicList
local useCallback = React.useCallback
local useRef = React.useRef
local useState = React.useState

local function WrapEntity(props)
	local health = useReplicatorValue(props.class.Replicator, "Health", 0)
	local maxHealth = useReplicatorValue(props.class.Replicator, "MaxHealth", 0)
	local shieldHealth = useReplicatorValue(props.class.Replicator, "Shield", 0)
	local v = useReplicatorValue(props.class.Replicator, "DisplayName", nil)
	local v2 = useReplicatorValue(props.class.Replicator, "Name", nil)
	local v3 = useReplicatorValue(props.class.Replicator, "Phase", nil)
	local v4 = v or v2 or "???"
	local v5 = useRef(v4)
	local state, setState = useState(0)

	useEffect(function()
		local current = v5.current

		if current ~= nil and current ~= "???" and current ~= v4 then
			setState(function(p)
				return p + 1
			end)
		end

		v5.current = v4
	end, { v4 })

	local markers = BossMarkers.forStats(props.class.Stats, v3)

	return createElement(NewEnemyHealth, {
		health = health,
		maxHealth = maxHealth,
		shieldHealth = shieldHealth,
		enemyName = v4,
		nameGlitchKey = state,
		revealAnchorPoint = 0,
		destroy = props.destroy,
		remove = props.remove,
		markers = markers
	})
end

local memo = React.memo(WrapEntity)

local function render()
	local v = useBosses()

	local state, setState = useState({})
	local count = tbl.count(state)

	local v2 = useCallback(function(p)
		setState(function(p2)
			local clone = tbl.clone(p2)
			clone[p] = nil
			return clone
		end)
	end, {})

	local v3 = useCallback(function(class)
		setState(function(p)
			local clone = tbl.clone(p)
			clone[class.EntityId] = createElement(memo, { class = class })

			return clone
		end)
	end, {})

	useEffect(function()
		for _, v4 in v do
			if not state[v4.EntityId] then
				v3(v4)
			end
		end

		for k in state do
			local v4 = false

			for _, v5 in v do
				if v5.EntityId == k then
					v4 = true
					break
				end
			end

			if not v4 then
				v2(k)
			end
		end
	end, { v })

	return React.createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.15),
			Size = UDim2.fromScale(2, 1.1)
		},
		{
			uIScale = createElement("UIScale", {
				Scale = math.clamp(math.map(count, 2, 3, 1, 0.8), 0.5, 1) * 1.05
			}),
			iListLayout = React.createElement("UIListLayout", {
				FillDirection = count > 3 and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				Padding = UDim.new(0.03, 0),
				SortOrder = Enum.SortOrder.LayoutOrder,
				Wraps = true
			}),
			uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 2.26823
			}),
			bossFrames = createElement(DynamicList, nil, state)
		}
	)
end

return function(_)
	return createElement(render)
end