local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ui = ReplicatedStorage.Shared.UI

local isRunning = RunService:IsRunning()

local Binder = require(ui.Components.Binder)
local Charm = require(ReplicatedStorage.Packages.Charm)
require(ui.Components.DelayedState)
local Fusion = require(ui.Fusion)
local ScreenQuery = require(ui.Components.ScreenQuery)
local New = Fusion.New
local value = Fusion.Value
local ForPairs = Fusion.ForPairs
local Children = Fusion.Children
local Cleanup = Fusion.Cleanup
local Computed = Fusion.Computed
local OnChange = Fusion.OnChange
local Observer = Fusion.Observer

local Sound2 = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)
Sound = Sound2

local parent = script.Parent.Parent.Parent
Controllers = parent.Controllers
SharedComponents = parent.Components
Components = script.Parent.Parent.Components
Views = script.Parent

local Icons2 = require(parent.Icons)
Icons = Icons2
local ViewScales2 = require(Views.ViewScales)
ViewScales = ViewScales2

local ViewController2 = require(Controllers.ViewController)
ViewController = ViewController2
local StoreController2 = require(Controllers.StoreController)
StoreController = StoreController2
local ViewStateStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.ViewStateStore)

local Navbar2 = require(Components.Navbar)
Navbar = Navbar2
local NavbarButton2 = require(Components.NavbarButton)
NavbarButton = NavbarButton2
local MobileNavBar = require(SharedComponents.MobileNavBar)
MobileNavbar = MobileNavBar
local MobileNavButton2 = require(SharedComponents.MobileNavButton)
MobileNavButton = MobileNavButton2
local Button2 = require(SharedComponents.Button)
Button = Button2
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2

local Home2 = require(Views.Home)
Home = Home2
local Skins2 = require(Views.Skins)
Skins = Skins2
local Emotes2 = require(Views.Emotes)
Emotes = Emotes2
local Tags2 = require(Views.Tags)
Tags = Tags2
local Gamepasses2 = require(Views.Gamepasses)
Gamepasses = Gamepasses2

local Credits2 = require(Views.Credits)
Credits = Credits2
local Tickets2 = require(Views.Tickets)
Tickets = Tickets2

local count = 0

local function fn(view) -- 7 equivalent calls inferred from this helper
	local v = { View = view, Layout = count, Size = value(nil) }

	count += 1
	return v
end

local v = {
	Home = fn(Home), -- inferred equivalent call
	Skins = fn(Skins), -- inferred equivalent call
	Emotes = fn(Emotes), -- inferred equivalent call
	Tags = fn(Tags), -- inferred equivalent call
	Gamepasses = fn(Gamepasses), -- inferred equivalent call
	Credits = fn(Credits), -- inferred equivalent call
	Tickets = fn(Tickets) -- inferred equivalent call
}

local function ComputerView(data)
	local pages = data.Pages
	local currentPage = data.CurrentPage
	local pageVisiblity = data.PageVisiblity or {}
	local delayedVisiblity = data.DelayedVisiblity or {}

	local emitter = ViewController:getEmitter("Inventory")
	local v2 = nil

	return New("Frame")({
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, -20),
		Size = UDim2.fromOffset(1200, 630),
		LayoutOrder = data.LayoutOrder,
		[Cleanup] = function()
			if v2 then
				v2:Destroy()
				v2 = nil
			end
		end,
		[Children] = {
			New("UIAspectRatioConstraint")({ AspectRatio = 1.9 }),
			New("UISizeConstraint")({
				MaxSize = Vector2.new(1200, 800),
				MinSize = Vector2.new(100, 500)
			}),
			Navbar({
				Position = UDim2.new(0.5, 0, 0, 20),
				AnchorPoint = Vector2.new(0, 0),
				CurrentPage = currentPage,
				Pages = pages,
				OnClose = data.OnClose,
				[Children] = { NavbarButton({
						Text = "Towers",
						Icon = Icons.Towers,
						Selected = value(false),
						LayoutOrder = 1,
						Clicked = function()
							emitter:Emit("Select", "Towers")
							ViewController:setView("Inventory")
						end
					}) }
			}),
			New("Frame")({
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.new(0.5, 0, 0, 90),
				BackgroundTransparency = 1,
				[Children] = { Computed(function()
						if v2 then
							v2:Destroy()
							v2 = nil
						end

						local name = currentPage:get()
						local v3 = v[name]

						if not v3 then
							return
						end

						local view = v3.View({
							CurrentTab = currentPage,
							LayoutOrder = v3.Layout,
							IsMobile = data.IsMobile,
							Visible = pageVisiblity[name],
							Delayed = delayedVisiblity[name]
						})

						view.Name = name
						v2 = view

						return view
					end) }
			})
		}
	})
end

local function MobileView(data)
	local pages = data.Pages
	local currentPage = data.CurrentPage

	local v2 = value(750)

	local v3 = New("UIPageLayout")({
		Circular = true,
		EasingStyle = Enum.EasingStyle.Cubic,
		GamepadInputEnabled = false,
		ScrollWheelInputEnabled = false,
		TouchInputEnabled = false,
		TweenTime = 0.25,
		Padding = UDim.new(0.2, 0),
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		VerticalAlignment = Enum.VerticalAlignment.Center
	})

	local v4 = nil
	local computed = Computed(function()
		if v4 then
			v4:Destroy()
			v4 = nil
		end

		local name = currentPage:get()
		local v5 = v[name]

		if not v5 then
			return
		end

		local size = v5.Size

		local scale = Computed(function()
			return math.floor(data.Size:get().X / 750 * (ViewScales[name] or 1) * 100) / 100
		end)

		local view = v5.View
		local v6 = {
			IsMobile = true,
			["Scale"] = scale,
			LayoutOrder = v5.Layout,
			Visible = value(true),
			Delayed = value(true),
			OnSize = function(p)
				size:set(p)
			end
		}
		local v7

		if not table.find({ "Gamepasses" }, name) then
			v7 = New("UIScale")({ Scale = scale })
		end

		v6[Children] = { v7 }
		local v8 = view(v6)

		v8.Name = name
		v4 = v8

		return v8
	end)

	local emitter = ViewController:getEmitter("Inventory")

	return New("Frame")({
		Position = UDim2.fromScale(0, 0),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[Cleanup] = function()
			if v4 then
				v4:Destroy()
			end
		end,
		[Children] = {
			New("UISizeConstraint")({
				MaxSize = Vector2.new(1200, 800),
				MinSize = Vector2.new(100, 300)
			}),
			MobileNavbar({
				Pages = pages,
				CurrentPage = currentPage,
				OnClose = data.OnClose,
				[Children] = { MobileNavButton({
						Text = "Towers",
						Icon = Icons.Towers,
						Selected = value(false),
						LayoutOrder = 1,
						Clicked = function()
							emitter:Emit("Select", "Towers")
							ViewController:setView("Inventory")
						end
					}) }
			}),
			New("ScrollingFrame")({
				AnchorPoint = Vector2.new(0, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
				BottomImage = "rbxassetid://6275896591",
				MidImage = "rbxassetid://6275893557",
				TopImage = "rbxassetid://6275890853",
				ScrollBarThickness = 12,
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 64, 0, 0),
				Size = UDim2.new(1, -64, 1, 0),
				ZIndex = 0,
				CanvasSize = Computed(function()
					local v5 = v[currentPage:get()]
					local v6 = v5 and v5.Size:get()

					if v6 then
						return UDim2.fromOffset(0, v6.Y + 20)
					end

					return UDim2.fromScale(0, 1)
				end),
				[OnChange("AbsoluteSize")] = function(p)
					v2:set(p.Y)
				end,
				[Children] = { v3, computed }
			})
		}
	})
end

return function(_)
	ViewController:init()
	StoreController:init()

	local currentPage = value("Home")
	local v2 = value(ViewStateStore.getCurrentView() == "Shop")
	local v3 = Charm.listen(ViewStateStore.getCurrentView, function(p)
		v2:set(p == "Shop")
	end)

	local v4 = value()
	local v5 = nil

	local pages = {
		{
			Name = "Home",
			Icon = "rbxassetid://6053791066",
			Size = UDim2.fromOffset(80, 44),
			LayoutOrder = 0
		},
		{ Name = "Skins", Icon = Icons.Crates },
		{ Name = "Emotes", Icon = Icons.Emotes },
		{ Name = "Tags", Icon = Icons.Tags },
		{ Name = "Gamepasses", Icon = Icons.GamepassesNav },
		{ Name = "Credits", Icon = Icons.Chest },
		{ Name = "Tickets", Icon = Icons.Tickets }
	}

	local binder = Binder(v2, function(p)
		if p then
			currentPage:set(v5 or "Home")

			return
		end

		v5 = currentPage:get()
		currentPage:set("")
	end)

	local binder2 = Binder(currentPage, function(p)
		if v2:get(false) and p ~= v5 and isRunning then
			Sound("Bleep"):Play()
		end
	end)

	local pageVisiblity = {}
	local delayedVisiblity = {}

	setmetatable(pageVisiblity, {
		__index = function(p, p2)
			local computed = Computed(function(): boolean
				return currentPage:get() == p2
			end)

			rawset(p, p2, computed)
			return computed
		end
	})

	setmetatable(delayedVisiblity, {
		__index = function(p, p2)
			local computed = Computed(function(): boolean
				return currentPage:get() == p2
			end)

			rawset(p, p2, computed)
			return computed
		end
	})

	local binder3 = Binder(ScreenQuery.IsMobile, function(isMobile)
		local v6 = v4:get(false)

		if v6 then
			v6:Destroy()
		end

		local v7 = if isMobile then MobileView else ComputerView
		v4:set((v7({
			Size = ScreenQuery.ScreenSize,
			CurrentPage = currentPage,
			PageVisiblity = pageVisiblity,
			DelayedVisiblity = delayedVisiblity,
			IsMobile = isMobile,
			Pages = pages,
			OnClose = function()
				ViewController:setView("Hotbar")
			end
		})))
	end)

	ViewController:getEmitter("Shop"):On("Select", function(value2)
		if currentPage:get() == "" then
			v5 = value2
		else
			currentPage:set(value2 or "Home")
		end
	end)

	return New("Frame")({
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Visible = Computed(function()
			local v6 = v2:get()

			if v6 and isRunning then
				Sound("ShopOpen"):Play()
			end

			return v6
		end),
		[Cleanup] = {
			binder,
			binder3,
			binder2,
			v3,
			function()
				local v6 = v4:get()

				if v6 then
					v6:Destroy()
				end
			end
		},
		[Children] = v4
	})
end