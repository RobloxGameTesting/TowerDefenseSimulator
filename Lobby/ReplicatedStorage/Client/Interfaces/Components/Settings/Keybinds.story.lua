local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Keybind = require(script.Parent.Keybind)
local Keybinds = require(script.Parent.Keybinds)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local createElement = React.createElement

local function Component()
	return createElement(Keybinds, { Title = "AYYO" }, {
		test = createElement(Keybind, { Name = "Test", Key = "W" }),
		test2 = createElement(Keybind, { Name = "Test2", Key = "X" }),
		test3 = createElement(Keybind, { Name = "Test3", Key = "Y" }),
		test4 = createElement(Keybind, { Name = "Test", Key = "Z" })
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(Component))

	return function()
		root:unmount()
	end
end