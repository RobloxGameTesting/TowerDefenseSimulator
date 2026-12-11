local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent.Parent)
local useState = React.useState
local createElement = React.createElement

local function generateUnits(value: number)
	local units = {}

	for _ = 1, value or 1 do
		table.insert(units, {})
	end

	return units
end

local function UpgradeContainer(_)
	local state, setState = useState(3)

	local function updateLevel(p: number) -- 2 equivalent calls inferred from this helper
		return function()
			setState((math.clamp(state + p, 0, 6)))
		end
	end

	return (createElement(parentModule, {
		Level = state,
		Tower = "Commander",
		Alignment = "Vertical",
		GlobalOptionsCoolDown = 30,
		GlobalOptionsStart = workspace:GetServerTimeNow(),
		Options = {
			{
				Name = "Bomb 1",
				Icon = 28591139,
				Level = state,
				Selected = 1,
				Cooldown = 30,
				MaxCooldown = 30,
				Values = {
					{ Name = "Fire", Icon = 28591139, Level = 0, Value = 1 },
					{ Name = "Ice", Icon = 28591139, Level = 2, Value = 2 },
					{ Name = "Poison", Icon = 28591139, Level = 3, Value = 3 },
					{ Name = "Confuse", Icon = 28591139, Level = 4, Value = 4 }
				}
			}
		},
		OnOption = function(p, p2)
			print("update to", p, p2)
		end,
		OnAbility = function(p: string): boolean
			warn("use ability", p)
			return true
		end,
		OnUpgrade = updateLevel(1), -- inferred equivalent call
		OnSell = updateLevel(-1) -- inferred equivalent call
	}))
end

return function(p)
	local element = createElement("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1
	}, {
		container = createElement(UpgradeContainer, {})
	})

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end