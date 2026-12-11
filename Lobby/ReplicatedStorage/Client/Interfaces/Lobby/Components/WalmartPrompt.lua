local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local RadioCloseButton = require(ReplicatedStorage.Client.Interfaces.Game.Components.Radio.RadioCloseButton)
local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)

local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)

local useGroupAnimation = ReactFlow.useGroupAnimation
local useSequenceAnimation = ReactFlow.useSequenceAnimation
local useAnimation = ReactFlow.useAnimation

local Spring = ReactFlow.Spring

local function TileSurfaceUI(props)
	local visible = props.Visible

	local v, v2 = useGroupAnimation({
		enable = useSequenceAnimation({
			{
				timestamp = 0,
				backgroundPosition = Spring({
					target = UDim2.new(0.5, 0, 0.5, 0),
					speed = 14,
					damper = 0.5
				}),
				backgroundSize = Spring({
					target = UDim2.new(1, 0, 1, 0),
					speed = 13,
					damper = 0.475
				}),
				backgroundRotation = Spring({ target = 0, speed = 13, damper = 0.475 })
			},
			{
				timestamp = 0.05,
				passImagePosition = Spring({
					target = UDim2.fromScale(0, 0.256),
					speed = 12,
					damper = 0.5
				}),
				perkImagePosition = Spring({
					target = UDim2.fromScale(0.733, 0.232),
					speed = 13,
					damper = 0.5
				}),
				purchaseButtonPosition = Spring({
					target = UDim2.fromScale(0.178, 0.579),
					speed = 10,
					damper = 0.475
				})
			},
			{
				timestamp = 0.1,
				passLogoPosition = Spring({
					target = UDim2.fromScale(0.5, -0.05),
					speed = 11,
					damper = 0.5
				})
			},
			{
				timestamp = 0.2,
				perkTextTransparency = Spring({ target = 0, speed = 15 })
			},
			{
				timestamp = 0.3,
				descriptionTextTransparency = Spring({ target = 0, speed = 10 })
			},
			{
				timestamp = 0.5,
				scrollingFrameTransparency = Spring({ target = 0.9, speed = 5 }),
				disclaimerTextTransparency = Spring({ target = 0, speed = 5 })
			}
		}),
		disable = useAnimation({
			backgroundPosition = Spring({ target = UDim2.new(0.5, 0, 0.75, 0), speed = 14 }),
			backgroundSize = Spring({ target = UDim2.new(0, 0, 0, 0), speed = 14 }),
			backgroundRotation = Spring({ target = 25, speed = 13 }),
			passLogoPosition = Spring({ target = UDim2.fromScale(0.5, 0.75), speed = 12 }),
			passImagePosition = Spring({ target = UDim2.fromScale(0, 0.75), speed = 12 }),
			perkImagePosition = Spring({ target = UDim2.fromScale(0.733, 0.75), speed = 13 }),
			scrollingFrameTransparency = Spring({ target = 1, speed = 10 }),
			descriptionTextTransparency = Spring({ target = 1, speed = 10 }),
			perkTextTransparency = Spring({ target = 1, speed = 10 }),
			disclaimerTextTransparency = Spring({ target = 1, speed = 10 }),
			purchaseButtonPosition = Spring({ target = UDim2.fromScale(0.178, 1), speed = 12 })
		})
	}, {
		backgroundPosition = UDim2.new(0.75, 0, 0.75, 0),
		backgroundSize = UDim2.new(0, 0, 0, 0),
		backgroundRotation = 25,
		passLogoPosition = UDim2.fromScale(0.5, 0.1),
		passImagePosition = UDim2.fromScale(0.5, 0.6),
		perkImagePosition = UDim2.fromScale(0.733, 0.45),
		purchaseButtonPosition = UDim2.fromScale(0.178, 1),
		descriptionTextTransparency = 1,
		scrollingFrameTransparency = 1,
		perkTextTransparency = 1,
		disclaimerTextTransparency = 1
	})

	useReactBindings(function(p)
		if p then
			v2("enable")
		else
			v2("disable")
		end
	end, { visible })

	return React.createElement("Frame", {
		Visible = props.Visible,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0.5, 50, 0.5, 50),
		BackgroundTransparency = 1,
		BorderSizePixel = 0
	}, {
		ContainerFrame = React.createElement("Frame", {
			Visible = props.Visible,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = v.backgroundPosition,
			Size = v.backgroundSize,
			BackgroundColor3 = Color3.fromRGB(93, 108, 236),
			BackgroundTransparency = 0,
			BorderSizePixel = 0,
			Rotation = v.backgroundRotation
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) })
		}, {
			UIStroke = React.createElement(
				"UIStroke",
				{
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 4,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Transparency = 0
				},
				{
					UIGradient = React.createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(224, 222, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 55, 255))
						}),
						Rotation = 90
					})
				}
			)
		}, {
			DiscoveredPassLogo = React.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = v.passLogoPosition,
				Size = UDim2.fromScale(0.826, 0.211),
				Image = "http://www.roblox.com/asset/?id=108409633085759",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 1
			})
		}, {
			DiscoveredPassImage = React.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0, 0),
				BackgroundTransparency = 1,
				Position = v.passImagePosition,
				Size = UDim2.fromScale(0.565, 0.459),
				Image = "http://www.roblox.com/asset/?id=101272047083800",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 1
			})
		}, {
			PerkImage = React.createElement("ImageLabel", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundTransparency = 1,
				Position = v.perkImagePosition,
				Size = UDim2.fromScale(0.345, 0.47),
				Image = "rbxassetid://103415189994638",
				ScaleType = Enum.ScaleType.Fit,
				ZIndex = 1
			}, {
				AspectRatio = React.createElement("UIAspectRatioConstraint", { AspectRatio = 1 })
			}, {
				UIGradient = React.createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.396, 0),
						NumberSequenceKeypoint.new(0.667, 0.581),
						NumberSequenceKeypoint.new(1, 1)
					}),
					Rotation = 90
				})
			})
		}, {
			PerkText = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.732, 0.684),
				Size = UDim2.fromScale(0.385, 0.164),
				FontFace = Font.fromId(11702779517, Enum.FontWeight.Bold),
				TextColor3 = Color3.fromRGB(44, 90, 237),
				TextTransparency = v.perkTextTransparency,
				Text = "Unlock The Discovered Farm Skin",
				TextScaled = true,
				TextWrapped = true,
				ZIndex = 1
			}, {
				UIStroke = React.createElement("UIStroke", {
					Color = Color3.fromRGB(255, 255, 255),
					Thickness = 2,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
					Transparency = v.perkTextTransparency
				})
			})
		}, {
			DescriptionText = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.141),
				Size = UDim2.fromScale(0.85, 0.135),
				FontFace = Font.fromId(11702779517, Enum.FontWeight.SemiBold),
				Text = "The Walmart Discovered Pass unlocks exclusive perks in games like Jailbreak & more!",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v.descriptionTextTransparency,
				TextScaled = true,
				TextWrapped = true,
				ZIndex = 1
			})
		}, {
			GlowButton = not props.hasGamepass and React.createElement(GlowButton, {
				AnchorPoint = Vector2.new(0, 0),
				Position = v.purchaseButtonPosition,
				Size = UDim2.fromScale(0.205, 0.135),
				clicked = props.onPurchase,
				color = Color3.fromRGB(255, 208, 69),
				text = "199"
			})
		}, {
			CloseButton = React.createElement(RadioCloseButton, {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1.029, -0.051),
				onActivated = props.onClose
			})
		})
	}, {
		ScrollingFrame = React.createElement("ScrollingFrame", {
			BackgroundColor3 = Color3.fromRGB(),
			BackgroundTransparency = v.scrollingFrameTransparency,
			Position = UDim2.fromScale(0.039, 0.801),
			Size = UDim2.fromScale(0.922, 0.165),
			BorderSizePixel = 0,
			ZIndex = 1,
			AutomaticCanvasSize = Enum.AutomaticSize.None,
			CanvasPosition = Vector2.new(0, 0),
			CanvasSize = UDim2.fromScale(0, 0.6),
			ElasticBehavior = Enum.ElasticBehavior.Never,
			ScrollBarThickness = 5,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ScrollingEnabled = true,
			BottomImage = "",
			TopImage = ""
		}, {
			UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.05, 0) })
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0.05, 0),
				PaddingRight = UDim.new(0.05, 0),
				PaddingTop = UDim.new(0.05, 0),
				PaddingBottom = UDim.new(0.05, 0)
			})
		}, {
			DisclaimerText = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 0),
				Size = UDim2.fromScale(1, 1),
				FontFace = Font.fromId(11702779517, Enum.FontWeight.Medium),
				Text = [[
Walmart Discovered Pass ("WDP") is a Roblox pass that provides benefits (also called perks) in select Roblox games. By purchasing WDP, you acknowledge that it will only give you a limited license to the virtual pass as detailed in the Roblox Terms of Use (roblox.com/info/terms), subject to the additional restrictions below. 

Purchasing a WDP will provide you with the benefits listed on the WDP purchase screen in Walmart Discovered (click on the game to see the benefits for that game). Benefits may change at any time. 
Additional benefits may be added in the future and will be listed on the WDP purchase screen. 

Any additional benefit added to WDP may be provided to you as a free bonus benefit. WALMART IS NOT OBLIGATED TO ADD ANY ADDITIONAL BENEFITS TO WDP. The addition of benefit(s) in the future does not guarantee that benefits) will continue to be added. WALMART MAY DISCONTINUE WDP AT ANY TIME, IN PART OR IN WHOLE, FOR ANY REASON, AND WITHOUT NOTICE.]],
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextTransparency = v.disclaimerTextTransparency,
				TextScaled = true
			})
		})
	}, {
		AspectRatio = React.createElement("UIAspectRatioConstraint", {
			AspectRatio = 128 / 91
		})
	})
end

return TileSurfaceUI