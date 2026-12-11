local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local Vignette = require(ReplicatedStorage.Client.Interfaces.Game.Components.Vignette)
local createElement = React.createElement
local useEffect = React.useEffect

local v = {
	"+",
	"-",
	"@",
	"#",
	"$",
	"%",
	"^",
	"&",
	"*",
	"(",
	")",
	"!",
	"[",
	"]"
}

return function(p)
	local scale, v2 = ReactFlow.useTween({
		info = TweenInfo.new(0.03, Enum.EasingStyle.Linear),
		start = 0,
		target = 1
	})

	local text, v3 = React.useBinding("Leave")
	local v4, v5 = React.useBinding(0)
	local backgroundTransparency, v6 = ReactFlow.useTween({
		info = TweenInfo.new(0.85, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		start = 1,
		target = 1
	})

	local v7, v8 = React.useBinding({ "Disconnected", p.kickMessage })

	v2({})

	useEffect(function()
		local heartbeatConnection = nil
		local thread = task.spawn(function()
			task.wait(5)
			local total = 0.4

			for _ = 1, 3 do
				v3(text:getValue() .. "?")
				task.wait(total)
				total += 0.4
			end

			task.wait(0.5)

			local v9 = {}

			local random = Random.new(100)

			local lastTime = tick()
			heartbeatConnection = RunService.Heartbeat:Connect(function(_)
				if tick() - lastTime >= 0.04 then
					lastTime = tick()
					v5(math.random(-1, 1))

					local value = v7:getValue()

					for k, v10 in v7:getValue() do
						local integer = random:NextInteger(1, #v10)

						if not v9[k] then
							v9[k] = {}
						end

						if v9[k][integer] then
							continue
						end

						v9[k][integer] = true

						local v11 = v[random:NextInteger(1, #v)]
						value[k] = v10:sub(1, integer - 1) .. v11 .. v10:sub(integer + 1)
					end

					v8(value)
				end
			end)

			task.delay(1.4, function()
				v6({ target = 0 })
			end)

			v3("")

			for _ = 1, 8 do
				v3(text:getValue() .. "?")
				task.wait(0.03)
			end
		end)

		return function()
			task.cancel(thread)

			if heartbeatConnection then
				heartbeatConnection:Disconnect()
			end
		end
	end, {})

	return createElement(
		"Frame",
		{
			Active = true,
			BackgroundColor3 = Color3.fromRGB(12, 12, 12),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		},
		{
			vignette = createElement(Vignette, {
				color = Color3.new(),
				transparency = backgroundTransparency:map(function(p2)
					return p2 - 0.1
				end)
			}),
			bright = createElement("Frame", {
				ZIndex = 99,
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = backgroundTransparency,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			}),
			alert = createElement("ImageButton", {
				Image = "rbxassetid://121200876836753",
				ImageColor3 = Color3.fromRGB(57, 59, 61),
				ImageRectOffset = Vector2.new(402, 494),
				ImageRectSize = Vector2.new(17, 17),
				ImageTransparency = 1,
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 9, 9, 11),
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(57, 59, 61),
				BorderSizePixel = 0,
				ClipsDescendants = true,
				Position = v4:map(function(p2)
					return UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(
						p2 + math.random(-1, 1) * 10,
						p2 + math.random(-1, 1) * 10
					)
				end),
				Rotation = v4:map(function(p2)
					return p2 + math.random(-1, 1) * p2 * 2
				end),
				Selectable = false,
				Size = UDim2.fromOffset(400, 246)
			}, {
				alertContents = createElement(
					"ImageLabel",
					{
						BackgroundTransparency = 1,
						BorderSizePixel = 0,
						Size = UDim2.fromOffset(400, 246)
					},
					{
						leave = createElement(
							"ImageLabel",
							{
								BackgroundTransparency = 1,
								LayoutOrder = 3,
								Size = UDim2.new(1, 0, 0, 36)
							},
							{
								layout = createElement("UIListLayout", {
									Padding = UDim.new(0, 12),
									SortOrder = Enum.SortOrder.LayoutOrder
								}),
								margin = createElement("UIPadding"),
								buttons = createElement(
									"ImageLabel",
									{
										BackgroundTransparency = 1,
										LayoutOrder = 3,
										Size = UDim2.new(1, 0, 0, 36)
									},
									{
										var_1 = createElement("ImageButton", {
											Image = "rbxassetid://121200876836753",
											ScaleType = Enum.ScaleType.Slice,
											SliceCenter = Rect.new(256, 256, 256, 256),
											AutoButtonColor = false,
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											LayoutOrder = 1,
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromOffset(352, 36),
											ZIndex = 100000000
										}, {
											buttonContent = createElement(
												"Frame",
												{
													BackgroundTransparency = 1,
													Size = UDim2.fromScale(1, 1)
												},
												{
													buttonMiddleContent = createElement(
														"Frame",
														{
															BackgroundTransparency = 1,
															Size = UDim2.fromScale(1, 1)
														},
														{
															uIListLayout = createElement("UIListLayout", {
																Padding = UDim.new(0, 5),
																FillDirection = Enum.FillDirection.Horizontal,
																HorizontalAlignment = Enum.HorizontalAlignment.Center,
																SortOrder = Enum.SortOrder.LayoutOrder,
																VerticalAlignment = Enum.VerticalAlignment.Center
															}),
															text = createElement("TextLabel", {
																FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json"),
																Text = text,
																TextColor3 = Color3.fromRGB(57, 59, 61),
																TextSize = 20,
																TextWrapped = true,
																BackgroundTransparency = 1,
																LayoutOrder = 2,
																Size = UDim2.fromOffset(900, 22)
															})
														}
													)
												}
											)
										}),
										margin1 = createElement("UIPadding")
									}
								)
							}
						),
						layout1 = createElement("UIListLayout", {
							Padding = UDim.new(0, 24),
							SortOrder = Enum.SortOrder.LayoutOrder
						}),
						middle = createElement(
							"ImageLabel",
							{
								BackgroundTransparency = 1,
								LayoutOrder = 2,
								Size = UDim2.new(1, 0, 0, 86)
							},
							{
								layout2 = createElement("UIListLayout", {
									SortOrder = Enum.SortOrder.LayoutOrder
								}),
								content = createElement(
									"ImageLabel",
									{ BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 86) },
									{
										padding = createElement("UIPadding"),
										bodyText = createElement("TextLabel", {
											FontFace = Font.new("rbxasset://fonts/families/BuilderSans.json"),
											Text = v7:map(function(list)
												return list[2]
											end),
											TextColor3 = Color3.fromRGB(189, 190, 190),
											TextSize = 20,
											TextWrapped = true,
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											LayoutOrder = 2,
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromOffset(338, 92)
										})
									}
								),
								padding1 = createElement("UIPadding")
							}
						),
						top = createElement(
							"ImageLabel",
							{
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								Size = UDim2.new(1, 0, 0, 52)
							},
							{
								titleArea = createElement(
									"ImageLabel",
									{
										BackgroundTransparency = 1,
										LayoutOrder = 1,
										Size = UDim2.new(1, 0, 0, 40)
									},
									{
										title = createElement("TextLabel", {
											FontFace = Font.new(
												"rbxasset://fonts/families/BuilderSans.json",
												Enum.FontWeight.Bold,
												Enum.FontStyle.Normal
											),
											Text = v7:map(function(list)
												return list[1]
											end),
											TextColor3 = Color3.fromRGB(255, 255, 255),
											TextSize = 25,
											TextTruncate = Enum.TextTruncate.AtEnd,
											TextWrapped = true,
											AnchorPoint = Vector2.new(0.5, 0.5),
											BackgroundTransparency = 1,
											LayoutOrder = 1,
											Position = UDim2.fromScale(0.5, 0.5),
											Size = UDim2.fromOffset(233, 27)
										}),
										underline = createElement("Frame", {
											BackgroundColor3 = Color3.fromRGB(255, 255, 255),
											BackgroundTransparency = 0.8,
											BorderSizePixel = 0,
											LayoutOrder = 2,
											Position = UDim2.fromOffset(0, 45),
											Size = UDim2.new(1, 0, 0, 1)
										}),
										padding2 = createElement("UIPadding")
									}
								),
								padding3 = createElement("UIPadding", {
									PaddingTop = UDim.new(0, 12)
								})
							}
						),
						padding4 = createElement("UIPadding", {
							PaddingBottom = UDim.new(0, 24),
							PaddingLeft = UDim.new(0, 24),
							PaddingRight = UDim.new(0, 24)
						})
					}
				),
				uIScale = createElement("UIScale", { Scale = scale })
			})
		}
	)
end