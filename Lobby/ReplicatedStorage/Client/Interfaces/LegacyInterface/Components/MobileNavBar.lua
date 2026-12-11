local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local value = Fusion.Value
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs

local parent = script.Parent

local MobileNavButton = require(parent.MobileNavButton)

local mobileNavBar = Elements.MobileNavBar

local v = { Stickers = true, Flairs = true }

local v2 = {
	Towers = 1,
	Crates = 2,
	Consumables = 3,
	Emotes = 4,
	Tags = 5,
	Charms = 6,
	Home = -1,
	Skins = 2,
	Gamepasses = 5,
	Credits = 6,
	Tickets = 7
}

return function(props)
	local currentPage = props.CurrentPage or value((props.Pages or {})[1] or "Home")
	local clone = mobileNavBar:Clone()

	return Hydrate(clone)({
		Size = props.Size,
		Position = props.Position,
		Visible = props.Visible,
		AnchorPoint = props.AnchorPoint,
		[Children] = {
			Hydrate(clone.Buttons)({
				[Children] = { New("ScrollingFrame")({
						Name = "ScrollingFrame",
						AutomaticCanvasSize = Enum.AutomaticSize.Y,
						CanvasSize = UDim2.new(),
						ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
						ScrollBarThickness = 1,
						Active = true,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.new(1, 0, 1, -66),
						[Children] = {
							props[Children],
							New("UIListLayout")({
								Name = "UIListLayout",
								HorizontalAlignment = Enum.HorizontalAlignment.Center,
								SortOrder = Enum.SortOrder.LayoutOrder
							}),
							ForPairs(props.Pages or {}, function(p, data)
								local name = data.Name

								if v[name] then
									return p, nil
								end

								return p, MobileNavButton({
									Text = name,
									Icon = data.Icon,
									LayoutOrder = v2[name] or data.LayoutOrder or p,
									Selected = Computed(function(): boolean
										return currentPage:get() == name
									end),
									Clicked = function()
										if currentPage:get() == name then
											return
										end

										if props.UpdatePage then
											props.UpdatePage(name)
										else
											currentPage:set(name)
										end
									end
								})
							end, function(_, instance)
								instance:Destroy()
							end)
						}
					}) }
			}),
			Hydrate(clone.Leave)({
				[OnEvent("Activated")] = function()
					if props.OnClose then
						props.OnClose()
					end
				end
			})
		}
	})
end