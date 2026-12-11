local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local _ = Fusion.Value
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnChange = Fusion.OnChange
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs

local parent = script.Parent
local NavbarButton = require(parent.NavbarButton)

local function getSelection(currentPage, name, p)
	local v = p or {
		Selection = Color3.fromRGB(255, 255, 255),
		Unselected = Color3.fromRGB(117, 117, 117)
	}

	return Computed(function()
		if name == currentPage:get() then
			return v.Selection
		end

		return v.Unselected
	end)
end

return function(props)
	local clone = Elements.Navbar:Clone()
	local currentPage = props.CurrentPage

	return Hydrate(clone)({
		Position = props.Position or clone.Position,
		AnchorPoint = Vector2.new(0.5, 0),
		[Children] = { Hydrate(clone.Buttons)({
				[Children] = {
					props[Children],
					ForPairs(props.Pages or {}, function(p, data)
						local navbarButton = NavbarButton({
							Size = data.ButtonSize,
							StrokeColor = getSelection(currentPage, data.Name),
							Icon = data.Icon,
							Text = data.Name,
							LayoutOrder = data.LayoutOrder or p,
							Clicked = function()
								if data.Name ~= props.CurrentPage:get() then
									currentPage:set(data.Name)
								end
							end
						})

						local size = navbarButton.Size
						navbarButton.Size = UDim2.new(size.X.Scale, size.X.Offset, 1, 0)
						return p, navbarButton
					end, function(_, instance)
						instance:Destroy()
					end),
					NavbarButton({
						Color = Color3.fromRGB(255, 60, 60),
						StrokeColor = Color3.fromRGB(168, 58, 58),
						Icon = "rbxassetid://9674219565",
						IconSize = UDim2.fromOffset(24, 24),
						IconPosition = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(44, 44),
						Transparency = 0,
						LayoutOrder = 1000,
						Text = "",
						Clicked = function()
							if props.OnClose then
								props.OnClose()
							end
						end
					})
				}
			}) }
	})
end