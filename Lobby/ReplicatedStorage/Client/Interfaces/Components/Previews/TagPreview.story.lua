local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local TagPreview = require(script.Parent.TagPreview)

local Event = React.Event

local createElement = React.createElement
local useState = React.useState

return function(p)
	local element = createElement(function()
		local state, setState = useState(false)

		return createElement("Frame", {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(600, 600),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 0.5,
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			[Event.MouseEnter] = function()
				setState(true)
			end,
			[Event.MouseLeave] = function()
				setState(false)
			end
		}, {
			uiCorner = createElement("UICorner", { CornerRadius = UDim.new(0.1, 0) }),
			tag = createElement(TagPreview, {
				Size = UDim2.fromScale(1, 1),
				name = "Rainbow",
				playing = state
			})
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end