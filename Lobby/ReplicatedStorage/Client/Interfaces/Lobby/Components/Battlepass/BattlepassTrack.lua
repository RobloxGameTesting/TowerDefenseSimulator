local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local BattlepassTrackValue = require(script.Parent.BattlepassTrackValue)

local Change = React.Change
local Fragment = React.Fragment

local useRef = React.useRef
local useState = React.useState
local useEffect = React.useEffect
local createElement = React.createElement
local memo = React.memo

local function claimKey(p: number, flag: boolean) -- 2 equivalent calls inferred from this helper
	return `{p}:{flag and "premium" or "regular"}`
end

local v = memo(function(props)
	local items = props.items
	local level = props.level
	local tiers = props.tiers
	local premium = props.premium
	local scrollRef = props.scrollRef
	local v = useRef(nil)
	local state, setState = useState({})

	local maxLevel = #items

	local v2 = {}
	local set = {}

	local function recordClaim(p: number, flag: boolean)
		local v3 = v2[p] or { regular = false, premium = false }

		if flag then
			v3.premium = true
		else
			v3.regular = true
		end

		v2[p] = v3
		local v4 = claimKey(p, flag) -- inferred equivalent call
		set[v4] = true
	end

	local children = {}

	for _, tier in tiers do
		if type(tier) == "table" and type(tier.index) == "number" then
			local index = tier.index
			local battlepass = tier.battlepass == true
			local v3 = v2[index] or { regular = false, premium = false }

			if battlepass then
				v3.premium = true
			else
				v3.regular = true
			end

			v2[index] = v3

			set[claimKey(index, battlepass)] = true -- inferred equivalent call
		elseif type(tier) == "number" then
			local v3 = v2[tier] or { regular = false, premium = false }

			v3.regular = true

			v2[tier] = v3
			set[`{tier}:regular`] = true
			local v4 = v2[tier] or { regular = false, premium = false }

			v4.premium = true

			v2[tier] = v4
			set[`{tier}:premium`] = true
		end
	end

	useEffect(function()
		local current = v.current
		v.current = set

		if not current then
			return
		end

		local set2 = {}

		for k in set do
			if not current[k] then
				set2[k] = true
			end
		end

		if not next(set2) then
			return
		end

		setState(set2)

		local thread = task.delay(0.1, function()
			setState({})
		end)

		return function()
			if coroutine.status(thread) ~= "dead" then
				task.cancel(thread)
			end
		end
	end, { set })

	for _, item in items do
		local level2 = item.level or 0

		local v3 = v2[level2] or {}
		local regular = v3.regular == true
		local premium2 = v3.premium == true
		local v4 = level2 == level + 1
		children[`track{level2}`] = createElement(BattlepassTrackValue, {
			LayoutOrder = level2,
			Visible = props.Visible,
			maxLevel = maxLevel,
			level = level2,
			locked = not (v4 or regular) or level + 2 < level2,
			completed = level2 <= level,
			selected = level2 == level + 1,
			regular = item.regular,
			premium = item.premium,
			premiumLocked = premium ~= true or premium2 == false,
			regularJustClaimed = state[`{level2}:regular`] == true,
			premiumJustClaimed = state[`{level2}:premium`] == true,
			Transparency = props.Transparency,
			scrollRef = scrollRef
		})
	end

	return createElement(Fragment, nil, children)
end)

return (memo(function(props)
	local items = props.items or {}
	local level = props.level or 0
	local tiers = props.tiers or {}
	local premium = props.premium == true

	local v2 = useRef()
	local state, setState = useState(UDim2.new())

	return createElement("ScrollingFrame", {
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0.5),
		AutomaticCanvasSize = Enum.AutomaticSize.None,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		CanvasSize = state,
		ScrollBarThickness = 0,
		Selectable = false,
		Position = props.Position or UDim2.fromScale(0.191, 0.679),
		Size = props.Size or UDim2.fromScale(0.806, 0.59),
		ZIndex = props.ZIndex or 2,
		ref = v2
	}, {
		uIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 10),
			[Change.AbsoluteContentSize] = function(p)
				local x = p.AbsoluteContentSize.X
				setState(UDim2.new(0, x, 0, 0))
			end
		}),
		content = createElement(v, {
			items = items,
			level = level,
			tiers = tiers,
			premium = premium,
			scrollRef = v2,
			Transparency = props.Transparency,
			Visible = props.Visible
		})
	})
end))