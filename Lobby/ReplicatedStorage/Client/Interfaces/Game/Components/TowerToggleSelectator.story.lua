local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TowerToggleSelectator = require(script.Parent.TowerToggleSelectator)
local createElement = React.createElement

local function render()
	local state, setState = React.useState(false)

	return createElement(TowerToggleSelectator, {
		model = workspace.Model,
		selected = state,
		enabled = true,
		onSelected = function()
			setState(function(p): boolean
				return not p
			end)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end