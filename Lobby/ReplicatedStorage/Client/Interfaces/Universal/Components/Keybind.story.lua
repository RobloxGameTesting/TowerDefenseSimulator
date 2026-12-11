local ReplicatedStorage = game:GetService("ReplicatedStorage")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Keybind = require(script.Parent.Keybind)

local createElement = React.createElement

local v = {
	{
		Key = Enum.KeyCode.ButtonY,
		ActionText = "RELOAD",
		CallBack = function(p)
			warn(`Reload: {p}`)
		end,
		Layout = 2,
		ScaleMultiplier = 0.6
	},
	{
		Key = Enum.KeyCode.ButtonB,
		ActionText = "EXIT",
		CallBack = function(p)
			warn(`Exit: {p}`)
		end,
		Layout = 3,
		ScaleMultiplier = 0.6
	},
	{
		Key = Enum.KeyCode.ButtonR2,
		ActionText = "FIRE",
		CallBack = function(p)
			warn(`Fire: {p}`)
		end,
		Layout = 1,
		ScaleMultiplier = 0.6
	}
}

local function keybind()
	local children = {}

	for _, v2 in v do
		children[v2.ActionText] = createElement(Keybind, v2)
	end

	return React.createElement(React.Fragment, nil, children)
end

local function render()
	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.new(1, -50, 1, -50),
		Size = UDim2.fromOffset(466, 278)
	}, {
		uIListLayout = createElement("UIListLayout", {
			Padding = UDim.new(0, 10),
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		uIScale = createElement("UIScale", { Scale = 0.8 }),
		fBind = createElement(keybind)
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end