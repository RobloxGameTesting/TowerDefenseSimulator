local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsFeedWindow = require(script.Parent.NewsFeedWindow)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local moduleScripts = {}

for _, moduleScript in ReplicatedStorage.Shared.Data.Newsfeeds:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		table.insert(moduleScripts, moduleScript)
	end
end

table.sort(moduleScripts, function(a, b): boolean
	local v, v2, v3 = string.match(a.Name, "v(%d+)%.(%d+)%.(%d+)")
	local v4, v5, v6 = string.match(b.Name, "v(%d+)%.(%d+)%.(%d+)")

	if v ~= v4 then
		return v4 < v
	end

	if v2 == v5 then
		return tonumber(v3) > tonumber(v6)
	end

	return tonumber(v2) > tonumber(v5)
end)

return function(p)
	local newsFeed = {}

	for _, moduleScript in ipairs(moduleScripts) do
		local module = require(moduleScript)
		table.insert(newsFeed, {
			Version = moduleScript.Name,
			Title = module.UpdateName,
			ImageId = module.ImageId,
			Sections = module.Sections
		})
	end

	local element = createElement(function()
		local state, setState = React.useState(true)

		local state2, setState2 = React.useState(newsFeed[1].Version)

		return createElement(NewsFeedWindow, {
			visible = state,
			closed = function()
				setState(false)
				task.wait(2)
				setState(true)
				setState2(newsFeed[1].Version)
			end,
			onSectionClicked = function(p2)
				setState2(p2)
			end,
			useLatest = true,
			commerceEnabled = true,
			newsFeed = newsFeed,
			selectedVersion = state2
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end