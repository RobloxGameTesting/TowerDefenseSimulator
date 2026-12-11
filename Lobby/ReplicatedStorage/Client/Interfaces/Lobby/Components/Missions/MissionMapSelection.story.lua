local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local MissionMapSelection = require(script.Parent.MissionMapSelection)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useState = React.useState
local mount = React.mount
local unmount = React.unmount

local function Content()
	local state, setState = useState({})
	local state2, setState2 = useState(true)

	local maps = {
		"Candy Valley",
		"Chess Board",
		"Dusty Bridges",
		"Black Spot Exchange",
		"Atlas Colosseum"
	}
	return createElement(MissionMapSelection, {
		maps = maps,
		mode = Enum2.Gamemode.Survival,
		completed = state,
		Visible = state2,
		cancelled = function()
			print("canclled!")

			setState2(false)

			task.delay(1, function()
				local v = {}

				for _, v2 in ipairs(maps) do
					if math.random(1, 4) <= 2 then
						table.insert(v, v2)
					end
				end

				setState(v)
				setState2(true)
			end)
		end
	})
end

return function(p)
	local element = createElement(Content)
	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end