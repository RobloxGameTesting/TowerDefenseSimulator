local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interfaces = ReplicatedStorage.Client.Interfaces
local Components = script.Parent.Parent.Components
local components = Interfaces.Components
local script = script

local Icons = require(Interfaces.LegacyInterface.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local IconButton = require(components.IconButton)
local Information = require(script.Information)
local NewNavbar = require(Components.NewNavbar)
local SideBar = require(script.SideBar)
local TabButton = require(Components.TabButton)

local useCallback = React.useCallback
local memo = React.memo
local createElement = React.createElement

return memo((memo(function(props)
	local onTabSelected = props.onTabSelected
	local tab = props.tab

	return createElement("Frame", {
		Size = UDim2.fromScale(0.633, 0.738),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Visible = props.Visible
	}, {
		UIAspect = createElement("UIAspectRatioConstraint", { AspectRatio = 1.5 }),
		uiSizeConstraint = createElement("UISizeConstraint", { MaxSize = Vector2.new(1e999, 1000) }),
		Information = createElement(Information, props),
		SideBar = createElement(SideBar, props),
		Navbar = createElement(NewNavbar, { Position = UDim2.fromScale(0.5, 0.07) }, {
			Enemies = createElement(TabButton, {
				icon = Icons.Enemies,
				layoutOrder = 1,
				title = "Enemies",
				selected = tab == "Enemies",
				selectable = true,
				clicked = useCallback(function()
					return onTabSelected("Enemies")
				end, { onTabSelected })
			}),
			Maps = createElement(TabButton, {
				icon = Icons.Maps,
				layoutOrder = 2,
				title = "Maps",
				selected = tab == "Maps",
				selectable = true,
				clicked = useCallback(function()
					return onTabSelected("Maps")
				end, { onTabSelected })
			}),
			Achievements = createElement(TabButton, {
				icon = Icons.Badge,
				layoutOrder = 3,
				title = "Achievements",
				selected = tab == "Achievements",
				selectable = true,
				clicked = useCallback(function()
					return onTabSelected("Achievements")
				end, { onTabSelected })
			}),
			Exit = createElement(IconButton, {
				Color = Color3.fromRGB(255, 79, 73),
				LayoutOrder = 4,
				Clicked = props.onClose
			})
		})
	})
end)))