local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)

require(ReplicatedStorage.Shared.Modules.GameState)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)
local useInGameTowers = require(ReplicatedStorage.Client.Interfaces.Hooks.useInGameTowers)
local usePrimaryPart = require(ReplicatedStorage.Client.Interfaces.Hooks.usePrimaryPart)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local createElement = React.createElement
local createPortal = ReactRoblox.createPortal
local useEffect = React.useEffect
local useBinding = React.useBinding
local useRef = React.useRef
local memo = React.memo
local joinBindings = React.joinBindings

local v = memo(function(p)
	local model = p.model
	local v = usePrimaryPart(model)
	local v2 = useTagReplicatorInstance(model, "TowerReplicator", "Tower")

	local v3, v4 = useBinding(0)
	local v5, v6 = useBinding(0)
	local v7, v8 = useBinding(0)
	local v9 = useRef(0)

	local mapped = joinBindings({ v7, v3 }):map(function(list)
		local item = list[1]
		local item2 = list[2]
		return UDim2.fromScale(math.clamp(item / item2, 0, 1), 1)
	end)

	local mapped2 = joinBindings({ v7, v3 }):map(function(list): boolean
		local item = list[1]
		local item2 = list[2]
		return item > 0 and item2 > 0
	end)

	useEffect(function()
		local v10 = Maid.new()

		if v2 then
			v4(v2:Get("MaxLifeTime") or 0)
			v6(v2:Get("LifeTime") or 0)

			v10:Mark(v2:GetStateChangedSignal("LifeTime"):Connect(function(value)
				v6(value or 0)
			end))
			v10:Mark(v2:GetStateChangedSignal("MaxLifeTime"):Connect(function(p2)
				v4(p2)
			end))
		end

		return function()
			v10:Sweep()
		end
	end, { v2 })

	usePooledEvent(RunService.Heartbeat, function(p2)
		v9.current += p2

		if v9.current < 0.1 then
			return
		end

		v9.current = 0

		local v10 = v3:getValue() or 0
		local v11 = v5:getValue() or 0

		if v10 <= 0 then
			return
		end

		v8(v11 + v10 - ServerTicks.getTime())
	end, {})

	return createPortal({
		lifeSpan = createElement("BillboardGui", {
			Enabled = mapped2,
			Size = UDim2.fromScale(3, 0.25),
			StudsOffset = Vector3.new(0, model:GetExtentsSize().Y / 2 + 0.2, 0),
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		}, {
			frame = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderColor3 = Color3.fromRGB(255, 255, 255),
				BorderSizePixel = 2,
				Size = UDim2.fromScale(1, 1)
			}, {
				frame1 = createElement("Frame", {
					BackgroundColor3 = Color3.fromRGB(255, 151, 33),
					BorderColor3 = Color3.fromRGB(255, 255, 255),
					BorderSizePixel = 0,
					Size = mapped
				})
			})
		})
	}, v, "lifeSpan")
end)

return function()
	local v2 = useInGameTowers()

	debug.profilebegin("UIFanout_TowerTimeSpans")
	local reduced = tbl.reduce(v2, function(p, p2, model)
		p[p2.UID] = createElement(v, { model = model })

		return p
	end, {})
	debug.profileend()

	return createElement(React.Fragment, {}, {
		children = createElement(React.Fragment, {}, reduced)
	})
end