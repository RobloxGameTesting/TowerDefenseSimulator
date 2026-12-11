local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local TowerUpgradeButton = require(parent.TowerUpgradeButton)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useBinding = React.useBinding

local function story()
	local state, setState = useState(12000)
	local state2, _ = useState("Tactical Blowback")
	local state3, _ = useState(5587698246)

	local state4, setState2 = useState(1)

	local state5, _ = useState(true)
	local state6, _ = useState(false)

	return createElement(TowerUpgradeButton, {
		Size = UDim2.fromOffset(300, 96),
		Position = UDim2.fromScale(0.5, 0.5),
		CanAfford = state5,
		IsLocked = state6,
		Level = state4,
		MaxLevel = 5,
		Cost = state,
		Name = state2,
		Icon = state3,
		Transparency = useBinding(0),
		OnUpgrade = function(p)
			if not p then
				return
			end

			if state4 == 5 then
				state4 = 0
				state = 12000
			end

			setState2(state4 + 1)
			setState(state + 1000)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(story))

	return function()
		root:unmount()
	end
end