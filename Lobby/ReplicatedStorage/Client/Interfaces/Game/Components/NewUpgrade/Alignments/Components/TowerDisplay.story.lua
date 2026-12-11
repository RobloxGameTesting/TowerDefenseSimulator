local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ui = ReplicatedStorage.Shared.UI

local parent = script.Parent
local TowerDisplay = require(parent.TowerDisplay)

local React = require(ui.React)
local ReactRoblox = require(ui.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local useBinding = React.useBinding

local function story()
	local v = {
		{ Name = "Lead", Icon = 12270724694 },
		{ Name = "Hidden", Icon = 12270723919 },
		{ Name = "Flying", Icon = 12270724272 }
	}

	local state, setState = useState(true)

	local state2, setState2 = useState("First Enemy")
	local state3, setState3 = useState({ table.clone(v[1]) })

	return createElement(TowerDisplay, {
		Size = UDim2.fromOffset(260, 190),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		CornerRadius = 8,
		Transparency = useBinding(0),
		TowerName = "Shotgunner",
		TowerDisplayName = "Display Shotgunner",
		TowerModel = nil,
		CanEditTower = state,
		TowerTarget = state2,
		TowerDetections = state3,
		OnTarget = function(p: string)
			setState2(p)

			if p == "First Enemy" then
				local v2 = math.random(1, #state3)
				table.remove(state3, v2)
				setState3(state3)
			elseif p == "Strongest" then
				local v2 = math.random(1, #v)
				local clone = table.clone(v[v2])
				table.insert(state3, clone)
				setState3(state3)

				setState(false)
				task.delay(3, function()
					setState(true)
				end)
			end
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