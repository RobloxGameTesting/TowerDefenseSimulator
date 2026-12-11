local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CurseUI = require(script.Parent.CurseUI)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local createElement = React.createElement
local useEffect = React.useEffect

local function render()
	local state, setState = React.useState("")
	local state2, setState2 = React.useState(false)
	local state3, setState3 = React.useState("")

	useEffect(function()
		local thread = task.delay(1, function()
			setState2(true)
		end)

		return function()
			task.cancel(thread)
		end
	end, {})

	return createElement(CurseUI, {
		cards = {
			{
				data = {
					icon = "rbxassetid://70426824265683",
					modifiers = { "All enemies have 50% more health.", "All enemies have 25% more speed." },
					title = "The Sun",
					votedFor = { 49601674 }
				}
			},
			{
				data = {
					icon = "rbxassetid://70426824265683",
					modifiers = { "All enemies have 50% more health.", "All enemies have 25% more speed." },
					title = "The Moon",
					votedFor = {}
				}
			},
			{
				data = {
					icon = "rbxassetid://70426824265683",
					modifiers = { "All enemies have 50% more health.", "All enemies have 25% more speed." },
					title = "The Stars",
					votedFor = {}
				}
			}
		},
		selected = state,
		clickedOn = state3,
		enabled = state2,
		onHover = function(p: string)
			setState(p)
		end,
		onUnhover = function()
			setState("")
		end,
		selectCurse = function(p: string)
			setState3(p)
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