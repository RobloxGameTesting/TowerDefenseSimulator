local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local New = Fusion.New
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local value = Fusion.Value
local Computed = Fusion.Computed
local Cleanup = Fusion.Cleanup
local Spring = Fusion.Spring

local purchaseButton = Elements.PurchaseButton
local parent = script.Parent.Parent.Parent
SharedComponents = script.Parent.Parent.Parent.Components

local Button2 = require(SharedComponents.Button)
Button = Button2

return function(props)
	local clone = purchaseButton:Clone()
	local thumbnail = clone.Thumbnail

	local v = value(false)
	local v2 = value(false)

	local hovering = value(false)
	local clicking = value(false)

	local visible = Computed(function()
		return v:get() or hovering:get()
	end)

	local computed = Computed(function()
		return v2:get() or clicking:get()
	end)

	return New("Frame")({
		Size = props.Size or UDim2.fromOffset(260, 153),
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		BackgroundTransparency = 1,
		Visible = props.Visible,
		[Cleanup] = { props[Cleanup] },
		[Children] = { New("Frame")({
				Size = UDim2.fromScale(1, 1),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.4,
				[Children] = {
					New("UICorner")({}),
					New("UIScale")({
						Scale = Spring(Computed(function(): number
							if computed:get() then
								return 0.95
							end

							return if visible:get() then 1.1 else 1
						end), 50, 0.8)
					}),
					Hydrate(clone)({
						Image = props.Background or "rbxassetid://8473994059",
						ImageColor3 = props.BackgroundColor or Color3.fromRGB(121, 121, 121),
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						[OnEvent("Activated")] = props.Clicked,
						[OnEvent("MouseEnter")] = function()
							v:set(true)
						end,
						[OnEvent("MouseLeave")] = function()
							v:set(false)
						end,
						[OnEvent("MouseButton1Down")] = function()
							v2:set(true)
						end,
						[OnEvent("MouseButton1Up")] = function()
							v2:set(false)
						end,
						[Children] = {
							Hydrate(thumbnail)({
								[Children] = { Hydrate(thumbnail.Icon)({
										Image = props.DisplayImage,
										Size = props.DisplayImageSize,
										Position = props.DisplayImagePosition,
										AnchorPoint = props.DisplayImageAnchorPoint
									}) }
							}),
							Hydrate(clone.PassType)({ Text = props.Type }),
							Hydrate(clone.Title)({ Text = props.Title }),
							Hydrate(clone.Glow)({ Visible = visible }),
							Hydrate(clone.DropShadow)({
								Visible = Computed(function(): boolean
									return not visible:get()
								end)
							}),
							props.Button and Button({
								Size = props.Button.Size or UDim2.fromOffset(240, 50),
								Position = UDim2.new(0.5, 0, 1, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
								IgnoreHover = true,
								NoScale = true,
								Icon = props.Button.Icon,
								Text = props.Button.Text,
								TextColor = props.Button.TextColor,
								TextStrokeColor = props.Button.TextStrokeColor,
								RichText = props.Button.RichText,
								TextStrokeTransparency = props.Button.TextStrokeTransparency,
								Color = props.Button.Color,
								Clicking = clicking,
								Hovering = hovering,
								ClickSound = "",
								Clicked = props.Clicked,
								[Children] = props.Button[Children]
							}),
							props[Children]
						}
					})
				}
			}) }
	})
end