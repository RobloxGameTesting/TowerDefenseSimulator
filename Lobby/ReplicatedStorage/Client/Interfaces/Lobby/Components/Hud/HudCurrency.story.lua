local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

local HudCurrency = require(script.Parent.HudCurrency)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)

local useScale = require(Hooks.useScale)

local Fragment = React.Fragment
local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function Frame(props)
	local v = useScale(1, nil, nil, true)
	print(v)

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = props.Position or UDim2.new(0.5 * v, 0, 0.5, 0),
		Size = props.Size or UDim2.fromScale(0.093 * v, 0.2 * v)
	}, {
		uIListLayout = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			VerticalAlignment = Enum.VerticalAlignment.Center
		}),
		content = createElement(Fragment, nil, props.children or {})
	})
end

return function(p)
	local element = createElement(function()
		local state, setState = useState(99999999999)
		local state2, setState2 = useState(99999999999)

		useEffect(function()
			task.spawn(function()
				task.wait(math.random(0, 1))
				setState2(state2 + math.floor((math.random(10, 50000))))
			end)
		end, { state2 })

		useEffect(function()
			task.spawn(function()
				task.wait(math.random(0, 1))
				setState(state + math.floor((math.random(10, 50000))))
			end)
		end, { state })

		return createElement(Frame, {}, {
			coins = createElement(HudCurrency, {
				LayoutOrder = 0,
				name = "Coins",
				icon = 6794338720,
				currency = state,
				textColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(254, 243, 23)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(216, 101, 0))
				}),
				textStrokeColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(45, 21, 0)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(83, 69, 18))
				})
			}),
			gems = createElement(HudCurrency, {
				LayoutOrder = 1,
				name = "Gems",
				icon = 6794338899,
				currency = state2,
				textColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(244, 201, 246)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 100, 234))
				}),
				textStrokeColor = ColorSequence.new({
					ColorSequenceKeypoint.new(0, Color3.fromRGB(107, 36, 94)),
					ColorSequenceKeypoint.new(1, Color3.fromRGB(102, 38, 99))
				})
			})
		})
	end)

	local root = ReactRoblox.createRoot(p)
	root:render(element)

	return function()
		root:unmount()
	end
end