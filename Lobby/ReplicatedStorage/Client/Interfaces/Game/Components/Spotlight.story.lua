local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
local Spotlight = require(script.Parent.Spotlight)
local createElement = React.createElement
local useEffect = React.useEffect

local function render(_)
	local state, setState = React.useState(false)
	local ref = React.useRef(nil)

	useEffect(function()
		local flag = true

		task.spawn(function()
			while flag do
				task.wait(3)

				setState(not state)
			end
		end)

		return function()
			flag = false
		end
	end, {})

	return createElement("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1 }, {
		highlightedElement = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(0.1, 0, 0.1, 0),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 0, 0),
			ref = ref
		}),
		spotlight = createElement(Spotlight, { rootRef = ref, visible = state })
	})
end

return function(p)
	local root = ReactRoblox.createRoot(p)
	root:render(createElement(render))

	return function()
		root:unmount()
	end
end