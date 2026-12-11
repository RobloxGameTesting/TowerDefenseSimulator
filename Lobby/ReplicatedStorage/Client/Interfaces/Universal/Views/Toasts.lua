local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Hooks = Interfaces.Hooks
local Components = Interfaces.Components

local NewNetwork = require(ReplicatedStorage.Shared.Modules.NewNetwork)
local React = require(ReplicatedStorage.Shared.UI.React)
local ToastController = require(ReplicatedStorage.Client.Controllers.Shared.ToastController)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local Toast = require(Components.Toast)

local useSound = require(Hooks.useSound)
local useViewEnabled = require(Hooks.useViewEnabled)

local createElement = React.createElement
local useEffect = React.useEffect
local useCallback = React.useCallback
local useState = React.useState
local useMemo = React.useMemo

local channel = NewNetwork.Channel("Toast")

return function()
	local v = useViewEnabled("Hotbar")
	local v2 = useViewEnabled("")

	local v3 = useSound("Notification", true)
	local state, setState = useState({})

	local v4 = useCallback(function(data)
		v3()

		setState(function(p)
			local clone = tbl.clone(p)

			tbl.insert(clone, {
				id = HttpService:GenerateGUID(false),
				title = data.title,
				icon = data.icon,
				description = data.description,
				duration = data.duration
			})

			return clone
		end)
	end, { state })

	useEffect(function()
		local v5 = channel:onEvent("Show", function(p)
			v4(p)
		end)

		local v6 = ToastController.onToastNotification(function(p)
			v4(p)
		end)

		return function()
			v5()
			v6()
		end
	end, { v4 })

	local v5 = useMemo(function()
		return tbl.reduce(state, function(p, props, layoutOrder)
			tbl.insert(p, createElement(Toast, {
				title = props.title,
				description = props.description,
				icon = props.icon,
				duration = props.duration,
				layoutOrder = layoutOrder,
				onLeave = function()
					setState(function(p2)
						return tbl.filter(p2, function(p3): boolean
							return p3.id ~= props.id
						end)
					end)
				end
			}))

			return p
		end, {})
	end, { state })

	return createElement("Frame", {
		Size = UDim2.fromOffset(400, 400),
		Position = UDim2.new(1, 0, 1, -40),
		AnchorPoint = Vector2.new(1, 1),
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Visible = v or v2
	}, {
		list = createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 10)
		}),
		items = createElement(React.Fragment, {}, v5)
	})
end