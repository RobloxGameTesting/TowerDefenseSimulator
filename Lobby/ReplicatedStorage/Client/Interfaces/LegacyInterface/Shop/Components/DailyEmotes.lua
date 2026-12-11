local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")

local Fusion = require(Shared.UI.Fusion)
local Scale = require(Shared.UI.Components.Scale)
local New = Fusion.New
local value = Fusion.Value
local Children = Fusion.Children
local ForValues = Fusion.ForValues
local Computed = Fusion.Computed
local Spring = Fusion.Spring

local parent = script.Parent.Parent.Parent

local Sound = require(ReplicatedStorage.Client.Modules.LegacyInterfaces.Components.Sound)

Controllers = parent.Controllers
SharedComponents = parent.Components
Components = script.Parent
local Icons2 = require(parent.Icons)
Icons = Icons2
local Comma2 = require(Shared.UI.Comma)
Comma = Comma2

local Button2 = require(SharedComponents.Button)
Button = Button2
local EmotePreview2 = require(Components.EmotePreview)
EmotePreview = EmotePreview2
local Title2 = require(Components.Title)
Title = Title2
local Transition2 = require(SharedComponents.Transition)
Transition = Transition2

local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2
local InventoryController2 = require(Controllers.InventoryController)
InventoryController = InventoryController2

local function getEmotePreview(name, emote)
	local preview = (emote.info or {}).Preview or {}

	return {
		Name = name,
		Offset = preview.Offset,
		Rotation = preview.Rotation,
		Zoom = preview.Zoom
	}
end

return function(props)
	ItemController:init()

	local visible = props.Visible or value(true)
	local expires = props.Expires or value("")

	return New("Frame")({
		AutomaticSize = Enum.AutomaticSize.X,
		Size = props.Size or UDim2.fromScale(0.5, 1),
		Position = props.Position or UDim2.fromScale(0, 0),
		AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
		BackgroundTransparency = 1,
		[Children] = {
			New("UIListLayout")({
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 10)
			}),
			New("Frame")({
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
				[Children] = {
					Title({
						Text = "Daily Emotes",
						Icons = "rbxassetid://9674141172",
						Position = UDim2.fromScale(0, 0),
						AnchorPoint = Vector2.new(0, 0)
					}),
					Title({
						Text = Computed(function()
							return "Restock in " .. expires:get()
						end),
						Position = UDim2.fromScale(1, 0),
						AnchorPoint = Vector2.new(1, 0),
						Size = UDim2.fromOffset(275, 40)
					}),
					props[Children]
				}
			}),
			New("Frame")({
				AutomaticSize = Enum.AutomaticSize.X,
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0),
				Size = UDim2.new(0, 0, 0, 390),
				BackgroundTransparency = 1,
				[Children] = {
					New("UIListLayout")({
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 20)
					}),
					ForValues(props.Emotes or {}, function(name)
						local emote = ItemController:emote(name)
						local ownsComputed = InventoryController:ownsComputed(emote)

						local price = emote.info.Price
						local purchaseType = ItemController:getPurchaseType(emote)

						local hovering = value(false)
						local clicking = value(false)

						local hovering2 = value(false)
						local clicking2 = value(false)

						local computed = Computed(function()
							return clicking:get() or clicking2:get()
						end)

						local glow = Computed(function()
							return hovering:get() or hovering2:get()
						end)

						local function fn()
							Sound("Click"):Play()

							if not ownsComputed:get() and props.OnPurchase then
								props.OnPurchase(emote)
							end
						end

						return New("Frame")({
							Size = UDim2.new(0, 240, 1, 0),
							BackgroundTransparency = 1,
							[Children] = EmotePreview({
								Name = name,
								Creator = emote.info.Creator,
								Preview = getEmotePreview(name, emote),
								Size = UDim2.fromScale(1, 1),
								Position = UDim2.fromScale(0.5, 0.5),
								AnchorPoint = Vector2.new(0.5, 0.5),
								Visible = visible,
								Clicked = fn,
								Clicking = clicking2,
								Hovering = hovering2,
								Glow = glow,
								[Children] = {
									Scale({
										Scale = Spring(Computed(function(): number
											if computed:get() then
												return 0.95
											end

											if glow:get() then
												return 1.05
											end

											return 1
										end), 50, 0.8)
									}),
									Button({
										Size = UDim2.fromScale(0.8, 0.12),
										Position = UDim2.fromScale(0.5, 1.02),
										AnchorPoint = Vector2.new(0.5, 0.5),
										Animate = false,
										ClickSound = "",
										Color = Computed(function()
											if ownsComputed:get() then
												return Color3.fromRGB(150, 150, 150)
											end

											return Color3.fromRGB(10, 220, 80)
										end),
										Icon = Computed(function()
											if ownsComputed:get() then
												return ""
											end

											return Icons[purchaseType] or ""
										end),
										Text = Computed(function()
											if ownsComputed:get() then
												return "Owned"
											end

											return string.format("%s", Comma(price.Value))
										end),
										Clicked = fn,
										Clicking = clicking,
										Hovering = hovering
									})
								}
							})
						})
					end, function(instance)
						instance:Destroy()
					end)
				}
			})
		}
	})
end