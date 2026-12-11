local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local useReactBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBinding)

local TooltipWindow = require(script.Parent.TooltipWindow)
local tooltipWindow = TooltipWindow.TooltipWindow
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local function Container()
	return createElement(tooltipWindow, {
		Visible = useReactBinding(true),
		Position = UDim2.fromOffset(50, 50),
		Header = "Engineer",
		Subject = "Hardcore Tower",
		Content = {
			{ Text = "Loren ipsum asdasdasd asdasd   " },
			{ Text = "Hello!" },
			{ Text = "Hello!" },
			{ Text = "Hello!" },
			{ Text = "Hello!" },
			{ Text = "1,000 Coins!", Icon = 6794338720 }
		}
	})
end

return function(p)
	local element = createElement(Container)
	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end