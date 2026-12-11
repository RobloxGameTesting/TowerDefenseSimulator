local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Button = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Inventory.Button)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)

local createElement = React.createElement
local memo = React.memo
local useEffect = React.useEffect
local useSpring = ReactFlow.useSpring
local useState = React.useState

local color = Color3.fromRGB(100, 130, 239)
local color2 = Color3.fromRGB(58, 222, 64)

local function SuggestionPopup(props)
	local nameColor = props.nameColor or Color3.fromRGB(255, 255, 255)
	local lifetime = props.lifetime or 0
	local currentTime = props.currentTime or workspace:GetServerTimeNow()
	local createdAt = props.createdAt or currentTime

	local v = not (lifetime > 0) and 1 or math.clamp((createdAt + lifetime - currentTime) / lifetime, 0, 1)

	local v2 = props.slideDirection == -1 and -1 or 1
	local zIndex = props.zIndex or 1
	local v3 = props.exiting and "exiting" or "entering"
	local state, setState = useState(v3)
	local v4 = v3 == "visible" and 0 or 1
	local v5, v6 = useSpring({
		start = v4,
		target = v4,
		speed = 22,
		damper = v3 == "entering" and 0.5 or 1
	})

	local v7, v8 = useSpring({ start = 1, target = 1, speed = 10, damper = 0.35 })

	local v9 = v3 ~= "exiting" and 0 or v2 * -360

	local rotation, v10 = useSpring({ start = v9, target = v9, speed = 8, damper = 0.5 })

	useEffect(function()
		setState(props.exiting and "exiting" or "visible")
	end, { props.exiting })

	useEffect(function()
		v6({
			target = state == "visible" and 0 or 1,
			damper = state == "visible" and 0.8 or 1
		})

		if state ~= "exiting" then
			v8({ target = 1 })
		end

		local threads = {}

		if state == "visible" then
			v10({
				target = v2 * -360,
				force = 0
			})

			table.insert(threads, task.delay(0.1, function()
				v8({ target = 1, force = 5 })
			end))
		end

		if state == "exiting" and props.onExited ~= nil then
			table.insert(threads, task.delay(0.35, props.onExited))
		end

		if #threads == 0 then
			return
		end

		return function()
			for _, v11 in threads do
				task.cancel(v11)
			end
		end
	end, { state })

	local mapped = v5:map(function(p)
		return UDim2.new(v2 * 1.1 * p, v2 * -8, 0, 0)
	end)

	local v11 = not props.exiting and state ~= "exiting"

	local v12 = {
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromOffset(370, 120),
		ZIndex = zIndex
	}

	local v13 = {
		BackgroundTransparency = 1,
		Position = mapped,
		Size = UDim2.fromScale(1, 1),
		ZIndex = zIndex
	}

	local children = {
		dropShadow = createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			Position = UDim2.fromScale(0.5, 0.5),
			ScaleType = Enum.ScaleType.Slice,
			Size = UDim2.new(1, 14, 1, 14),
			SliceCenter = Rect.new(14, 14, 64, 24),
			ZIndex = zIndex - 1
		}),
		background = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			BackgroundTransparency = 0.4,
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			ZIndex = zIndex
		}, {
			corner = createElement("UICorner", { CornerRadius = UDim.new(0, 8) })
		}),
		sender = createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.new(0, 0, 0.45, 0),
			ZIndex = zIndex + 1
		}, {
			list = createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 10),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Bottom
			}),
			icon = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = not props.icon and "" or `rbxassetid://{props.icon}`,
				ImageColor3 = Color3.fromRGB(255, 255, 255),
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(90, 90),
				ZIndex = zIndex + 1
			}),
			info = createElement("Frame", {
				BackgroundTransparency = 1,
				LayoutOrder = 1,
				Size = UDim2.new(1, -45, 1, 0),
				ZIndex = zIndex + 1
			}, {
				list = createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				padding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 1),
					PaddingTop = UDim.new(0, 1)
				}),
				header = createElement("Frame", {
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Size = UDim2.new(1, 0, 0.6, 0),
					ZIndex = zIndex + 1
				}, {
					list = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						Padding = UDim.new(0, 4),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					name = createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/Montserrat.json",
							Enum.FontWeight.Heavy,
							Enum.FontStyle.Normal
						),
						LayoutOrder = 1,
						Size = UDim2.new(0, 0, 1, 0),
						Text = props.sourceName,
						TextColor3 = nameColor,
						TextSize = 20,
						TextWrapped = false,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = zIndex + 1
					}, {
						stroke = createElement("UIStroke", {
							Color = Color3.fromRGB(0, 0, 0),
							LineJoinMode = Enum.LineJoinMode.Bevel,
							Thickness = 2,
							Transparency = 0.5
						})
					}),
					suggested = createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						BackgroundTransparency = 1,
						FontFace = Font.new(
							"rbxasset://fonts/families/Montserrat.json",
							Enum.FontWeight.Heavy,
							Enum.FontStyle.Normal
						),
						LayoutOrder = 2,
						Size = UDim2.new(0, 0, 1, 0),
						Text = "suggested:",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 20,
						TextWrapped = false,
						TextXAlignment = Enum.TextXAlignment.Left,
						ZIndex = zIndex + 1
					}, {
						stroke = createElement("UIStroke", {
							Color = Color3.fromRGB(0, 0, 0),
							LineJoinMode = Enum.LineJoinMode.Bevel,
							Thickness = 2,
							Transparency = 0.5
						})
					})
				}),
				subheader = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/Montserrat.json",
						Enum.FontWeight.SemiBold,
						Enum.FontStyle.Normal
					),
					LayoutOrder = 2,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 0.35, 0),
					Text = props.detail,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 20,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = zIndex + 1
				}, {
					stroke = createElement("UIStroke", {
						Color = Color3.fromRGB(0, 0, 0),
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = 2,
						Transparency = 0.5
					})
				})
			})
		}),
		buttons = 0,
		timer = 0,
		notification = 0
	}

	local v14 = {
		AnchorPoint = Vector2.new(0.5, 1),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.85),
		Size = UDim2.new(1, 0, 0, 0),
		ZIndex = zIndex + 1
	}
	local v15 = {
		list = createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Top
		}),
		padding = createElement("UIPadding", { PaddingBottom = UDim.new(0, -8) }),
		view = 0,
		dismiss = 0
	}
	local view

	if props.showView ~= false then
		view = createElement(Button, {
			automaticSize = Enum.AutomaticSize.None,
			color = color,
			dontScale = true,
			dontUseRatio = true,
			layoutOrder = v2 == -1 and 2 or 1,
			onClick = props.onView,
			scaleMultiplier = 0.5,
			size = UDim2.fromOffset(160, 30),
			text = "View",
			textSize = 16,
			zIndex = zIndex + 1
		})
	end

	v15.view = view

	v15.dismiss = createElement(Button, {
		automaticSize = Enum.AutomaticSize.None,
		color = color2,
		dontScale = true,
		dontUseRatio = true,
		layoutOrder = v2 == -1 and 1 or 2,
		onClick = props.onDismiss,
		scaleMultiplier = 0.5,
		size = UDim2.fromOffset(160, 30),
		text = "OK",
		textSize = 16,
		zIndex = zIndex + 1
	})
	children.buttons = createElement("Frame", v14, v15)

	children.timer = createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.925),
		Size = UDim2.new(0.95, 0, 0, 2),
		ZIndex = zIndex + 1
	}, {
		frame = createElement("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(v, 1),
			ZIndex = zIndex + 1
		})
	})
	local notification

	if v11 then
		local v16 = {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 43, 47),
			BorderSizePixel = 0,
			Position = 0,
			Size = 0,
			ZIndex = 0
		}
		local position

		if v2 == -1 then
			position = UDim2.fromScale(1, 0)
		else
			position = UDim2.fromScale(0, 0)
		end

		v16.Position = position

		v16.Size = v7:map(function(p: number)
			return UDim2.fromScale(p * 0.35, p * 0.35)
		end)

		v16.ZIndex = zIndex + 1
		notification = createElement("Frame", v16, {
			aspectRatio = createElement("UIAspectRatioConstraint", { AspectRatio = 1 }),
			corner = createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			stroke = createElement("UIStroke", {
				Color = Color3.fromRGB(89, 0, 1),
				LineJoinMode = Enum.LineJoinMode.Round,
				Thickness = 2
			}),
			player = createElement("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				FontFace = Font.new(
					"rbxasset://fonts/families/Montserrat.json",
					Enum.FontWeight.Heavy,
					Enum.FontStyle.Normal
				),
				Position = UDim2.fromScale(0.5, 0.5),
				Rotation = rotation,
				Size = UDim2.fromScale(0.8, 0.8),
				Text = "!",
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 20,
				TextWrapped = true,
				ZIndex = zIndex + 1
			}, {
				stroke = createElement("UIStroke", {
					Color = Color3.fromRGB(89, 0, 1),
					LineJoinMode = Enum.LineJoinMode.Round,
					Thickness = 2
				})
			})
		})
	end

	children.notification = notification
	return createElement("Frame", v12, {
		bin = createElement("Frame", v13, children)
	})
end

return memo(SuggestionPopup)