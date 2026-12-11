local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local module = require("./ToastMessage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Sift = require(ReplicatedStorage.Packages.Sift)
require(ReplicatedStorage.Shared.Modules.Signal)

local createElement = React.createElement
local useState = React.useState
local useRef = React.useRef
local useEffect = React.useEffect

local function useNotificationList(p)
	local state, setState = useState({})
	local v = useRef(0)

	local onEvent = p.onEvent

	useEffect(function()
		if not onEvent then
			return
		end

		local connection = onEvent:Connect(function(message, value)
			setState(function(p2)
				local clone = table.clone(p2)
				v.current += 1
				local v2 = {
					id = HttpService:GenerateGUID(false),
					message = message,
					order = -v.current
				}

				table.insert(clone, 1, v2)

				task.delay(value or 5, function()
					setState(function(list)
						local index = table.find(list, v2)

						if not index then
							return list
						end

						local clone2 = table.clone(list)
						table.remove(clone2, index)
						return clone2
					end)
				end)

				while #clone > 4 do
					table.remove(clone)
				end

				return clone
			end)
		end)

		return function()
			connection:Disconnect()
		end
	end, { onEvent })

	return state
end

local function ToastNotification(p)
	local merged = Sift.Dictionary.merge({
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0.1),
		Position = UDim2.fromScale(0.8, 0.3),
		AnchorPoint = Vector2.new(0.5, 0),
		ZIndex = 10
	}, p.native or {})

	local v = useNotificationList({ onEvent = p.onEvent })
	local children = {}

	for _, v2 in v do
		children[v2.id] = createElement(module, {
			native = {
				Size = UDim2.fromScale(1, 0.1),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				TextXAlignment = Enum.TextXAlignment.Center,
				TextScaled = true,
				LayoutOrder = v2.order
			},
			text = v2.message
		})
	end

	return createElement("Frame", merged, {
		UIListLayout = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			Padding = UDim.new(0, 5)
		}),
		Content = createElement(ReactFlow.DynamicList, { children = children })
	})
end

return React.memo(ToastNotification)