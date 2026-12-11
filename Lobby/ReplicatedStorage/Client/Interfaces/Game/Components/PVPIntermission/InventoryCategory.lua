local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Network = require(ReplicatedStorage.Shared.UI.Network)
local React = require(ReplicatedStorage.Shared.UI.React)
local TowerInventoryButton = require(script.Parent.TowerInventoryButton)

local ViewController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ViewController)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)

local createElement = React.createElement

local channel = Network.Channel("Inventory")

return function(props)
	local v = useCache("Inventory.Troops", {})

	local v2 = React.useMemo(function()
		local children = {}

		for k, item in props.Items do
			if not v[item.name] then
				continue
			end

			local equipped = table.find(props.EquippedTroops, item.name) ~= nil

			children[item.name] = createElement(TowerInventoryButton, {
				Idx = k,
				Name = item.name,
				Locked = false,
				Equipped = equipped,
				OnClick = function()
					print("clic")
					local v2, v3

					if equipped then
						v2, v3 = channel:InvokeServer("Unequip", "PVPTower", item.name)
					else
						v2, v3 = channel:InvokeServer("Equip", "PVPTower", item.name)
					end

					if not v2 then
						ViewController:init()
						ViewController:notifyError(v3 or "Error equipping/unequipping tower")
					end
				end
			})
		end

		return children
	end, { props.Items, v, props.EquippedTroops })

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.Idx,
		Visible = next(v2) ~= nil,
		Size = UDim2.new(1, -16, 0, 0)
	}, {
		holder = createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromOffset(0, 40),
			Size = UDim2.fromScale(1, 0)
		}, {
			uIGridLayout = createElement("UIGridLayout", {
				CellPadding = UDim2.fromOffset(8, 8),
				CellSize = UDim2.fromOffset(118, 118),
				SortOrder = Enum.SortOrder.LayoutOrder
			}),
			content = React.createElement(React.Fragment, {}, v2)
		}),
		header = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 40)
			},
			{
				divider = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					BackgroundColor3 = Color3.fromRGB(113, 113, 113),
					BorderSizePixel = 0,
					Position = UDim2.new(0.5, 0, 1, -6),
					Size = UDim2.new(1, -40, 0, 2)
				}),
				title = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/SourceSansPro.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = `{string.upper(props.Name)} TOWERS`,
					TextColor3 = props.Color,
					TextSize = 25,
					TextXAlignment = Enum.TextXAlignment.Left,
					AnchorPoint = Vector2.new(0.5, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.new(1, 0, 1, -10)
				}, {
					uIStroke2 = createElement("UIStroke", {
						LineJoinMode = Enum.LineJoinMode.Miter,
						Thickness = 2,
						Transparency = 0.5
					})
				})
			}
		)
	})
end