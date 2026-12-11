local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local StatsPanel = require(parent.StatsPanel)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local function story()
	local v = { 5577896365, 5577895610, 5577896808, 5591343189 }
	local state, setState = useState({
		{ Icon = 5577896365, Value = 10 },
		{ Icon = 5577896365, Value = 0.05 },
		{ Icon = 5577896365, Value = 1000 }
	})

	useEffect(function()
		local flag = true

		local function generateValue() -- 2 equivalent calls inferred from this helper
			local v2 = math.random(0, 5)
			local v3 = math.random(1, 4)

			if v3 == 1 then
				return v2 * 100
			elseif v3 == 2 then
				return v2 / 100
			elseif v3 == 3 then
				return v2 + 0.5
			end

			return v2
		end

		local function cloneTable(items)
			local clones = {}

			for k, item in pairs(items) do
				clones[k] = table.clone(item)
			end

			return clones
		end

		task.spawn(function()
			task.wait(1)

			while flag do
				local v2 = math.random(1, 4)

				if v2 == 1 then
					local icon = v[math.random(1, #v)]
					local value = generateValue() -- inferred equivalent call
					setState(function(p)
						local tbl = cloneTable(p)
						table.insert(tbl, { Icon = icon, Value = value })
						return tbl
					end)
				elseif v2 < 4 then
					setState(function(list)
						if #list > 1 then
							list = cloneTable(list)
							table.remove(list, math.random(1, #list))
						end

						return list
					end)
				else
					setState(function(list)
						local v3 = math.random(1, #list)
						local tbl = cloneTable(list)
						local v4 = tbl[v3]
						v4.Value = generateValue() -- inferred equivalent call
						return tbl
					end)
				end

				if math.random(1, 3) < 2 then
					task.wait(1)
				end
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(StatsPanel, {
		Size = UDim2.fromOffset(95, 0),
		Position = UDim2.fromScale(0.5, 0.4),
		AnchorPoint = Vector2.new(0.5, 0),
		Stats = state
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end