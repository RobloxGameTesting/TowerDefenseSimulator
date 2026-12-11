local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local EnemyHealth = require(script.Parent.EnemyHealth)
local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect

local v = { "Wox", "Fallen King", "Nuclear Monster", "Molten Boss", "Glitch" }

local function HealthContainer(_)
	local children = {}
	local v2 = {}

	for i, name in ipairs(v) do
		local state, setState = useState(100)
		local compact, shield

		if i == #v then
			compact = true
			shield = 30
		end

		children[name] = createElement(EnemyHealth, {
			Name = name,
			DisplayName = name == "Wox" and "Woxxy" or nil,
			Health = state,
			MaxHealth = 100,
			Visible = state > 0,
			Compact = compact,
			LayoutOrder = i,
			Shield = shield
		})

		if not shield then
			v2[name] = { state, setState }
		end
	end

	useEffect(function()
		local flag = true

		task.spawn(function()
			local random = Random.new()
			local v3 = {}

			while flag do
				task.wait(random:NextNumber(0.5, 1))
				local v4 = false

				for k, list in pairs(v2) do
					local v5, v6 = unpack(list)
					local v7 = v3[k] or v5

					if v7 <= 0 then
						continue
					end

					local v8 = v7 - random:NextInteger(10, 20)
					v6(v8)

					v3[k] = v8
					v4 = true
				end

				if not v4 then
					flag = false
				end
			end
		end)

		return function()
			flag = false
		end
	end, {})

	local v3 = useScale(1.8)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, 0, 0, 160 * v3),
		Size = UDim2.fromOffset(768, 64)
	}, {
		uIListLayout = createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, 20 * v3)
		}),
		enemyHealth = React.createElement(React.Fragment, {}, children)
	})
end

return function(p)
	local element = createElement(HealthContainer, {})
	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end