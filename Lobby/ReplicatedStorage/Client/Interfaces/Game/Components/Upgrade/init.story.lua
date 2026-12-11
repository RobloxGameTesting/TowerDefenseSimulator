local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent)
local useState = React.useState
local createElement = React.createElement

local function UpgradeContainer(_)
	local state, setState = useState(0)

	local function updateLevel(p: number) -- 2 equivalent calls inferred from this helper
		return function()
			setState((math.clamp(state + p, 0, 6)))
		end
	end

	return (createElement(parentModule, {
		Level = state,
		Tower = "Scout",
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