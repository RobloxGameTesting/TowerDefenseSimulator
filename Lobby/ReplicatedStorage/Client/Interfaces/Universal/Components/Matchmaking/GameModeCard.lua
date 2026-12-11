local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Abbreviate = require(ReplicatedStorage.Shared.Modules.Abbreviate)

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local React = require(ReplicatedStorage.Shared.UI.React)
require(ReplicatedStorage.Shared.UI.ReactTypes)
local RewardInfo = require(script.Parent.RewardInfo)
local useAttribute = require(ReplicatedStorage.Client.Interfaces.Hooks.useAttribute)

local useGamepass = require(ReplicatedStorage.Client.Interfaces.Hooks.useGamepass)
local usePooledEvent = require(ReplicatedStorage.Client.Interfaces.Hooks.usePooledEvent)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useTween = require(ReplicatedStorage.Client.Interfaces.Hooks.useTween)

local createElement = React.createElement
local useBinding = React.useBinding
local useEffect = React.useEffect
local useRef = React.useRef
local Event = React.Event
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()

local function GameModeCard(props)
	local visible = props.Visible ~= false
	local count = props.count or useBinding(0)
	local clicked = props.clicked
	local layoutOrder = props.LayoutOrder or 1

	local playerLevel = props.playerLevel
	local levelLock = props.levelLock

	local gamepass = props.gamepass
	local attribute = props.attribute

	local ref = useRef()

	local v, v2 = useBinding(Vector2.zero)
	local v3, v4 = useBinding(Vector2.zero)
	local v5, v6 = useBinding(false)
	local v7, v8 = useBinding(false)

	local v9, v10 = useTween(0, TweenInfo.new(0.5, Enum.EasingStyle.Exponential), true, true)
	local mapped = v9:map(function(p)
		return 1 - p
	end)

	local v11 = useSound("Click")

	local thickness, v12 = useSpring(0, 0.8, 30, true)
	local scale, v13 = useSpring(1, 0.7, 30, true)
	local imageColor, v14 = useTween(
		Color3.fromRGB(102, 102, 102),
		TweenInfo.new(0.2, Enum.EasingStyle.Sine),
		true,
		true
	)

	local v15 = levelLock and playerLevel < levelLock
	local v16 = props.disabled or v15
	local v17, v18

	if gamepass == nil then
		v17 = nil
		v18 = nil
	else
		v17, v18 = useGamepass(gamepass)
		v16 = v15 and not v17
	end

	if attribute ~= nil then
		local v19 = useAttribute(LocalPlayer, attribute) == true
		v17 = v17 or v19
		v16 = v15 and not v17
	end

	usePooledEvent(RunService.Heartbeat, function(p)
		v4(v3:getValue():Lerp(v:getValue(), p * 10))
	end, {})

	usePooledEvent(mouse.Move, function()
		local current = ref.current

		if v16 or not (current and v7:getValue()) then
			return
		end

		local absolutePosition = current.AbsolutePosition
		local absoluteSize = current.AbsoluteSize

		local v19 = (mouse.X - absolutePosition.X) / absoluteSize.X
		local v20 = (mouse.Y - absolutePosition.Y) / absoluteSize.Y

		v2(Vector2.new(math.round((v19 - 0.5) * 30 / 2) * 2, math.round((v20 - 0.5) * 30 / 2) * 2 / 2))
	end, { v16 })

	useEffect(function()
		local thread = task.delay(0.05 * (layoutOrder - 1), function()
			v10(visible and 1 or 0)
		end)

		return function()
			if thread then
				task.cancel(thread)
			end
		end
	end, { layoutOrder, visible })

	local v19 = {
		Size = props.Size or UDim2.fromScale(1, 1),
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1
	}

	local v20 = {
		BackgroundColor3 = Color3.fromRGB(33, 33, 33),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = "",
		ref = ref,
		Position = mapped:map(function(p)
			return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 100 * p)
		end),
		[Event.MouseButton1Down] = function()
			v13(1.02)
			v12(4)
			v6(true)
		end,
		[Event.MouseButton1Up] = function()
			local value = v5:getValue()

			v13(v7:getValue() and 1.1 or 1)
			v12(v7:getValue() and 2 or 0)

			v6(false)
			v11()

			if value and clicked then
				if gamepass ~= nil and not v17 and v15 then
					v18()
				elseif v15 and not v17 then
					Notification.Create({
						Text = `You need to be level {levelLock} to play this gamemode!`,
						Color = Color3.fromRGB(255, 0, 0)
					})
				else
					clicked()
				end
			end
		end,
		[Event.MouseEnter] = function()
			v12(2)
			v13(1.1)
			v8(true)
			v14(Color3.fromRGB(201, 201, 201))
		end,
		[Event.MouseLeave] = function()
			v13(1)
			v12(0)
			v8(false)
			v2(Vector2.zero)
			v14(Color3.fromRGB(102, 102, 102))
		end
	}
	local children = {
		uIScale = createElement("UIScale", { Scale = scale }),
		rewardInfo = props.rewardInfo and createElement(RewardInfo, {
			rewardInfo = props.rewardInfo
		}),
		container = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.5, 0.02),
			Size = UDim2.fromScale(1, 0.2)
		}, {
			textLabel1 = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.ExtraBold,
					Enum.FontStyle.Normal
				),
				Text = props.title,
				TextColor3 = props.titleColor or Color3.fromRGB(255, 255, 255),
				TextTransparency = mapped,
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.02),
				Size = UDim2.fromScale(1, 0.6)
			}, {
				uIStroke = createElement(
					"UIStroke",
					{ Color = Color3.fromRGB(102, 102, 102), Transparency = mapped, Thickness = 4 },
					{
						uIGradient = createElement("UIGradient", {
							Color = ColorSequence.new({
								ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
								ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 40))
							}),
							Rotation = 90
						})
					}
				),
				uIPadding = createElement("UIPadding", {
					PaddingLeft = UDim.new(0.1, 0),
					PaddingRight = UDim.new(0.1, 0)
				})
			}),
			uIAspectRatioConstraint = createElement("UIAspectRatioConstraint", {
				AspectRatio = 3.5,
				DominantAxis = Enum.DominantAxis.Height
			}),
			textLabel2 = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.SemiBold,
					Enum.FontStyle.Normal
				),
				Text = props.subTitle,
				TextColor3 = props.subTitleColor or Color3.fromRGB(255, 170, 0),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextTransparency = mapped,
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.65),
				Size = UDim2.fromScale(1, 0.35)
			}, {
				uIStroke1 = createElement("UIStroke", {
					Color = (props.subTitleColor or Color3.fromRGB(255, 170, 0)):Lerp(Color3.fromRGB(0, 0, 0), 0.4),
					Transparency = mapped,
					Thickness = 2
				}, {
					uIGradient1 = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 40, 40))
						}),
						Rotation = 90
					})
				}),
				uIPadding1 = createElement("UIPadding", {
					PaddingTop = UDim.new(0.1, 0),
					PaddingBottom = UDim.new(0.1, 0)
				})
			})
		}),
		canvasGroup = 0,
		textLabel3 = 0,
		dropShadow = 0,
		frame = 0,
		locked = 0,
		children = 0
	}

	local v21 = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		GroupColor3 = v16 and Color3.fromRGB(83, 83, 83) or Color3.fromRGB(255, 255, 255),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = mapped,
		ZIndex = 0
	}

	local children2 = {
		uICorner = createElement("UICorner"),
		background = 0,
		character = 0,
		uIStroke2 = 0
	}

	local v22 = {
		Image = typeof(props.background) == "string" and props.background or `rbxassetid://{props.background or 17524202802}`,
		ImageColor3 = 0,
		ScaleType = 0,
		AnchorPoint = 0,
		BackgroundColor3 = 0,
		BorderColor3 = 0,
		BorderSizePixel = 0,
		Size = 0,
		Position = 0
	}
	imageColor = v16 and Color3.fromRGB(102, 102, 102) or imageColor
	v22.ImageColor3 = imageColor
	v22.ScaleType = Enum.ScaleType.Crop
	v22.AnchorPoint = Vector2.new(0.5, 0.5)
	v22.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	v22.BorderColor3 = Color3.fromRGB(0, 0, 0)

	v22.Size = UDim2.fromScale(2, 2)
	v22.Position = v3:map(function(p)
		return UDim2.new(0.5, p.X * 0.6, 0.5, p.Y * 0.6)
	end)
	children2.background = createElement("ImageLabel", v22, {
		uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint", {
			DominantAxis = Enum.DominantAxis.Height
		})
	})

	children2.character = createElement("ImageLabel", {
		Image = typeof(props.character) == "string" and props.character or `rbxassetid://{props.character or 16455010332}`,
		ScaleType = Enum.ScaleType.Fit,
		AnchorPoint = props.characterAnchorPoint or Vector2.new(0.45, 0.85),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Size = props.characterSize or UDim2.fromScale(1.8, 1.8),
		ZIndex = 2,
		Position = v3:map(function(p)
			return UDim2.new(0.5, p.X, 1, p.Y)
		end)
	}, {
		uIAspectRatioConstraint2 = createElement("UIAspectRatioConstraint")
	})

	children2.uIStroke2 = createElement("UIStroke", {
		Color = Color3.fromRGB(255, 255, 255),
		Thickness = thickness,
		Transparency = mapped
	})
	children.canvasGroup = createElement("CanvasGroup", v21, children2)

	children.textLabel3 = createElement("TextLabel", {
		FontFace = Font.new("rbxassetid://11702779517", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
		Text = count:map(function(p)
			return `{Abbreviate(p)} Playing`
		end),
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextScaled = true,
		TextSize = 14,
		TextWrapped = true,
		TextTransparency = mapped,
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = v16 and Color3.fromRGB(48, 54, 66) or Color3.fromRGB(8, 9, 11),
		BackgroundTransparency = v9:map(function(p)
			return 1 - p * 0.75
		end),
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.975),
		Size = UDim2.fromScale(0.9, 0.08),
		Visible = count:map(function(p)
			return p and p > 0
		end)
	}, {
		uIPadding2 = createElement("UIPadding", {
			PaddingBottom = UDim.new(0.25, 0),
			PaddingLeft = UDim.new(0.25, 0),
			PaddingRight = UDim.new(0.25, 0),
			PaddingTop = UDim.new(0.25, 0)
		})
	})

	children.dropShadow = createElement("ImageLabel", {
		Image = "rbxassetid://9239716855",
		ImageTransparency = v9:map(function(p)
			return 1 - 0.8 * p
		end),
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(14, 14, 64, 24),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(27, 42, 53),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 14, 1, 14),
		ZIndex = -1
	})

	children.frame = props.popular and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(44, 232, 81),
		BackgroundTransparency = mapped,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1.05),
		Size = UDim2.fromScale(0.7, 0.08)
	}, {
		uIAspectRatioConstraint3 = createElement("UIAspectRatioConstraint", { AspectRatio = 6 }),
		uICorner1 = createElement("UICorner"),
		dropShadow1 = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = v9:map(function(p)
				return 1 - 0.8 * p
			end),
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1
		}),
		imageLabel = createElement("ImageLabel", {
			Image = "rbxassetid://16381447184",
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.1, 0.5),
			Size = UDim2.fromScale(0.2, 0.6)
		}, {
			uIAspectRatioConstraint4 = createElement("UIAspectRatioConstraint")
		}),
		textLabel4 = createElement("TextLabel", {
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.ExtraBold,
				Enum.FontStyle.Normal
			),
			Text = "Most Popular!",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextTransparency = mapped,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0.2, 0),
			Size = UDim2.fromScale(0.8, 1)
		}, {
			uIPadding3 = createElement("UIPadding", {
				PaddingBottom = UDim.new(0.1, 0),
				PaddingLeft = UDim.new(0.05, 0),
				PaddingRight = UDim.new(0.1, 0),
				PaddingTop = UDim.new(0.1, 0)
			}),
			uIStroke3 = createElement("UIStroke", {
				Color = Color3.fromRGB(32, 171, 55),
				Transparency = mapped,
				Thickness = 2
			})
		})
	})

	children.locked = v16 and createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5
	}, {
		uIAspectRatioConstraint = createElement("UIAspectRatioConstraint"),
		lock = createElement("ImageLabel", {
			Image = "rbxassetid://1197061307",
			ImageTransparency = mapped,
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(27, 42, 53),
			Position = UDim2.fromScale(0.5, 0.52),
			Size = UDim2.fromScale(0.4, 0.4),
			ZIndex = 10
		}, {
			uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
		}),
		textLabel = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.disabledText or "LOCKED",
			TextColor3 = Color3.fromRGB(153, 153, 153),
			TextScaled = true,
			TextSize = 14,
			TextTransparency = v9:map(function(p)
				return 1 - 0.6 * p
			end),
			TextWrapped = props.disabledTextWrapped == nil or props.disabledTextWrapped,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Position = props.disabledTextPosition or UDim2.fromScale(0.5, 0.55),
			Size = UDim2.fromScale(1, 0.2),
			AutomaticSize = Enum.AutomaticSize.Y
		}, {
			uIStroke = createElement("UIStroke", { Thickness = 4, Transparency = 0.8 }),
			uiAspectRatioConstraint = createElement("UIAspectRatioConstraint", { AspectRatio = 2 })
		})
	})

	children.children = createElement(React.Fragment, {}, props.children or {})
	return createElement("Frame", v19, {
		content = createElement("TextButton", v20, children)
	})
end

return GameModeCard