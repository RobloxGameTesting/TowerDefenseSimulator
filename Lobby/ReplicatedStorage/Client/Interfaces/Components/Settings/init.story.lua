local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local parentModule = require(script.Parent)
local createElement = React.createElement
local useState = React.useState
local function cloneTable(state)
	local tbl = {}

	for k, item in pairs(state) do
		if type(k) == "table" and not getmetatable(k) then
			tbl[k] = cloneTable(item)
		else
			tbl[k] = item
		end
	end

	return tbl
end

local function Component()
	local state, setState = useState({})

	return createElement(parentModule, {
		Settings = state,
		UpdateSetting = function(p, p2)
			local tbl = cloneTable(state)
			tbl[p] = p2
			setState(tbl)
		end
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end