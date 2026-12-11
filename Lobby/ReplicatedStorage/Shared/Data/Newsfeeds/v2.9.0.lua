local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ImageCaption = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ImageCaption)

local function imageLabel(text, image) -- 2 equivalent calls inferred from this helper
	return function(layoutOrder, p)
		return ImageCaption({
			Transparency = p.Transparency,
			LayoutOrder = layoutOrder,
			Image = image,
			Text = text
		})
	end
end

local function saleDetails(p)
	return `<font color="rgb(250,72,72)">{p}</font>`
end

local function gamepassItems(maxItemsPerRow, offers) -- 3 equivalent calls inferred from this helper
	return {
		Type = "GamepassItems",
		Props = { maxItemsPerRow = maxItemsPerRow, Offers = offers }
	}
end

return {
	UpdateName = "SUMMER, EXIT STAGE LEFT",
	ImageId = 89093542711696,
	Sections = {
		{
			Name = "Update Log:",
			Content = {
				{
					Type = "Log",
					Props = {
						HeaderName = "End of Summer Skin Drop",
						HeaderSubject = "Summer may be coming to an end, but we're not letting it go without one last celebration!",
						Points = {
							imageLabel(nil, 116507746540860), -- inferred equivalent call
							"We've added five new summer-themed skins to close out Summer. Check out Beach Mortar, Beach Demoman, Pool Day Crook Boss, Surfs Up Warlock, and Abyssal Enforcer in the Beach crate.",
							imageLabel(nil, 124314768113050) -- inferred equivalent call
						}
					}
				},
				{
					Type = "Items",
					Props = {
						Minimize = 0.6,
						Items = {
							{ Type = "tower", Name = "Mortar", Skin = "Beach", Details = "Beach" },
							{ Type = "tower", Name = "Demoman", Skin = "Beach", Details = "Beach" },
							{
								Type = "tower",
								Name = "Crook Boss",
								Skin = "Pool Day",
								Details = "Pool Day"
							},
							{
								Type = "tower",
								Name = "Warlock",
								Skin = "Surfs Up",
								Details = "Surfs Up"
							},
							{
								Type = "tower",
								Name = "EvolvedEnforcer",
								DisplayName = "Enforcer",
								Skin = "Abyssal",
								Details = "Abyssal"
							},
							{
								Type = "crate",
								Name = "Beach26",
								Details = "<font color=\"rgb(80,255,130)\">4,500 Coins or Robux</font>"
							}
						}
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderName = "Labor Day Sale",
						HeaderSubject = "In addition to the skin drop, we’ve introduced the following sales through September 8th:",
						Points = {}
					}
				},
				{
					Type = "Log",
					Props = {
						Points = { "Mercenary Base, Gatling Gun, and Hacker will be 30% off." }
					}
				},
				gamepassItems(3, { -- inferred equivalent call
					{
						name = "Mercenary Base",
						gamepassId = 786591818,
						details = "<font color=\"rgb(250,72,72)\">30% OFF</font>"
					},
					{
						name = "Gatling Gun",
						gamepassId = 924927232,
						details = "<font color=\"rgb(250,72,72)\">30% OFF</font>"
					},
					{
						name = "Hacker",
						gamepassId = 1252103819,
						details = "<font color=\"rgb(250,72,72)\">30% OFF</font>"
					}
				}),
				{
					Type = "Log",
					Props = {
						Points = { "Crook Boss, Warden, and Engineer will be 25% off." }
					}
				},
				gamepassItems(3, { -- inferred equivalent call
					{
						name = "Crook Boss",
						gamepassId = 6757455,
						details = "<font color=\"rgb(250,72,72)\">25% OFF</font>"
					},
					{
						name = "Warden",
						gamepassId = 99570026,
						details = "<font color=\"rgb(250,72,72)\">25% OFF</font>"
					},
					{
						name = "Engineer",
						gamepassId = 40385775,
						details = "<font color=\"rgb(250,72,72)\">25% OFF</font>"
					}
				}),
				{
					Type = "Log",
					Props = {
						Points = { "We'll have Warlock and Sledger also on sale for you to purchase, as well." }
					}
				},
				gamepassItems(2, { -- inferred equivalent call
					{
						name = "Warlock",
						gamepassId = 1558344290,
						details = "<font color=\"rgb(250,72,72)\">ON SALE</font>"
					},
					{
						name = "Sledger",
						gamepassId = 13534631,
						details = "<font color=\"rgb(250,72,72)\">ON SALE</font>"
					}
				}),
				{
					Type = "Log",
					Props = {
						Points = { "Following up the tower sales, VIP will be put on a 20% discount — alongside a 15% discount across all Currency Packs." }
					}
				},
				{
					Type = "Log",
					Props = {
						HeaderSubject = "<font color=\"rgb(255,255,255)\">Please note: After this Labor Day celebration, Gladiator and Commando will be taken off sale. Now is your last chance to snag these!</font>",
						Points = {}
					}
				}
			}
		},
		{
			Name = "Bug Fixes and Changes:",
			Content = {
				{
					Type = "Log",
					Props = {
						Points = {
							"Hid enemy targeting UI for towers that cannot change targeting modes.",
							"Updated Shop and Inventory icons."
						}
					}
				}
			}
		}
	}
}