local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local TowerUpgradeStats = require(parent.TowerUpgradeStats)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding
local useEffect = React.useEffect

local function story()
	local v = {
		{ Text = "10 → 11", Icon = 5577896365 },
		{ Text = "Hidden Detection", Icon = 12270723919 },
		{
			Text = "Another Upgrade",
			Expand = { "First Effect", "Second Effect" }
		},
		{
			Text = "Upgraded Bombs",
			Expand = { "Acid Bombs", "30% Damage Buff", "0.5 Tick" }
		}
	}

	local v2 = {
		{ Text = "20 → 40", Icon = 5577895610 },
		{ Text = "Lead Detection", Icon = 12270724694 },
		{ Text = "Call to Arms (22.5% Firerate Buff)" },
		{
			Text = "Another Upgrade",
			Expand = { "Little Different" }
		}
	}

	local state, setState = useState(v)

	useEffect(function()
		local flag = true

		task.spawn(function()
			task.wait(1)

			while flag do
				setState(v)
				task.wait(1.5)

				if not flag then
					break
				end

				setState(v2)
				task.wait(1.5)
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement(TowerUpgradeStats, {
		Size = UDim2.fromOffset(316, 170),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		CornerRadius = 8,
		Visible = useBinding(true),
		UpgradeStats = state
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end