local ReplicatedStorage = game:GetService("ReplicatedStorage")

local GlowButton = require(ReplicatedStorage.Client.Interfaces.Components.GlowButton)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local ModifiersFrame = require(script.ModifiersFrame)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactFlow = require(ReplicatedStorage.Packages.ReactFlow)
local SelectedModifiers = require(script.SelectedModifiers)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local memo = React.memo
local createElement = React.createElement
local useEffect = React.useEffect

local useSpring = ReactFlow.useSpring

local function LobbyModifierSelector(props)
	local v, v2 = useSpring({ target = 0, start = 2, damper = 0.6, speed = 12 })

	local v3, v4 = useSpring({ target = 0, start = 0, damper = 0.8, speed = 8 })

	local transparency, v5 = useSpring({ target = 1, start = 1, damper = 1, speed = 7 })

	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)

	local v6 = useTransparencyModifier(transparency)

	useEffect(function()
		local v7 = Maid.new()

		if ref.current then
			v7:Mark(ref.current.Changed:Connect(function()
				local text = string.lower(ref.current.Text)

				for _, guiObject in ref2.current:GetChildren() do
					if guiObject:IsA("GuiObject") then
						guiObject.Visible = string.find(string.lower(guiObject.Name), text, 1, true) and true or false
					end
				end
			end))
		end

		return function()
			v7:Sweep()
		end
	end, { ref })

	useEffect(function()
		if props.visible then
			v2({ target = 0, speed = 12 })
			v4({ target = 1 })
			v5({ target = 0, speed = 7 })
		else
			v2({ target = 2 })
			v4({ target = 0 })
			v5({ target = 1, speed = 30 })
		end
	end, { props.visible })

	local children = {}

	for _, modifier in props.modifiers do
		if props.selectedModifiers[modifier.name] then
			children[modifier.name] = createElement("ImageLabel", {
				BackgroundTransparency = 1,
				Image = `rbxassetid://{modifier.icon}`,
				ScaleType = Enum.ScaleType.Fit
			})
		end
	end

	return createElement(
		"Frame",
		{
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(1, 0.950782)
		},
		{
			uIAspectRatioConstraint = React.createElement("UIAspectRatioConstraint", {
				AspectRatio = 1.86883
			}),
			background = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.new(),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.322564, 0.801485),
				BackgroundTransparency = 1
			}, {
				backgroundFrame = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(0, 0, 0),
					Position = v:map(function(p)
						return UDim2.fromScale(0.5, p + 0.5)
					end),
					Size = UDim2.fromScale(1, 1),
					ZIndex = -1,
					BackgroundTransparency = v6(0)
				}, {
					uICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0.02, 0) }),
					uIStroke = React.createElement("UIStroke", {
						Color = Color3.fromRGB(53, 53, 53),
						Thickness = 2
					}),
					uIScale = React.createElement("UIScale", {
						Scale = v3:map(function(p)
							return p
						end)
					})
				}),
				title = React.createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					Position = v:map(function(p)
						return UDim2.fromScale(0.406101 - p / 10, 0.0312769)
					end),
					Size = UDim2.fromScale(0.770598, 0.0486027),
					Text = "Game Modifiers",
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = v6(0)
				}),
				modifiers = createElement(ModifiersFrame, {
					modifiers = props.modifiers or {},
					visible = props.visible,
					holderRef = ref2
				}),
				selectedModifiers = createElement(SelectedModifiers, {
					modifiers = children,
					total = #props.modifiers,
					visible = props.visible
				}),
				bar = createElement(
					"Frame",
					{
						BackgroundTransparency = 1,
						Position = UDim2.fromScale(0, 0.0935601),
						Size = UDim2.fromScale(1, 0.0668287)
					},
					{
						uIListLayout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Horizontal,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							Padding = UDim.new(0.013, 0),
							SortOrder = Enum.SortOrder.LayoutOrder,
							VerticalAlignment = Enum.VerticalAlignment.Center
						})
					},
					{
						search = createElement("Frame", {
							BackgroundColor3 = Color3.new(),
							Position = UDim2.fromScale(0.553425, 0.209091),
							Size = UDim2.fromScale(0.93, 0.581818),
							LayoutOrder = 3,
							BackgroundTransparency = 1,
							Visible = v6(0):map(function(p): boolean
								return p < 1
							end)
						}, {
							main = createElement("Frame", {
								BackgroundColor3 = Color3.new(),
								Position = v:map(function(p)
									return UDim2.fromScale(0.5, 0.5 - p / 1.85)
								end),
								BackgroundTransparency = v6(0),
								Size = UDim2.fromScale(1, 1),
								AnchorPoint = Vector2.new(0.5, 0.5),
								LayoutOrder = 3
							}, {
								uICorner = React.createElement("UICorner", {
									CornerRadius = UDim.new(0.15, 0)
								}),
								uIStroke = React.createElement("UIStroke", {
									Color = Color3.new(1, 1, 1),
									Thickness = 2,
									Transparency = v6(0)
								}),
								selection = React.createElement(
									"Frame",
									{
										BackgroundColor3 = Color3.fromRGB(124, 124, 124),
										Size = UDim2.fromScale(1, 1),
										BackgroundTransparency = v6(0.55)
									},
									{
										uICorner = React.createElement("UICorner", {
											CornerRadius = UDim.new(0.15, 0)
										}),
										uIGradient = React.createElement("UIGradient", {
											Rotation = -90,
											Transparency = NumberSequence.new({
												NumberSequenceKeypoint.new(0, 0.4375),
												NumberSequenceKeypoint.new(0.268171, 0.725),
												NumberSequenceKeypoint.new(1, 1)
											})
										})
									}
								),
								textButton = React.createElement("TextButton", {
									BackgroundTransparency = 1,
									FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
									Size = UDim2.fromScale(1, 1),
									Text = "",
									TextColor3 = Color3.new(),
									TextScaled = true
								}),
								textLabel = React.createElement("TextBox", {
									Active = false,
									BackgroundTransparency = 1,
									CursorPosition = -1,
									FontFace = Font.new(
										"rbxasset://fonts/families/GothamSSm.json",
										Enum.FontWeight.Heavy,
										Enum.FontStyle.Normal
									),
									PlaceholderColor3 = Color3.new(1, 1, 1),
									PlaceholderText = "[Search]",
									TextTransparency = v6(0),
									Selectable = false,
									Size = UDim2.fromScale(1, 1),
									Text = "",
									TextColor3 = Color3.new(1, 1, 1),
									TextScaled = true,
									TextXAlignment = Enum.TextXAlignment.Left,
									ZIndex = 2,
									ref = ref
								}, {
									uIPadding = React.createElement("UIPadding", {
										PaddingBottom = UDim.new(0.1, 0),
										PaddingLeft = UDim.new(0.03, 0),
										PaddingRight = UDim.new(0.1, 0),
										PaddingTop = UDim.new(0.1, 0)
									})
								}),
								imageLabel = React.createElement("ImageLabel", {
									AnchorPoint = Vector2.new(1, 0.5),
									BackgroundTransparency = 1,
									Image = "rbxassetid://107096977214246",
									Position = UDim2.fromScale(1, 0.5),
									ScaleType = Enum.ScaleType.Fit,
									Size = UDim2.fromScale(0.133047, 1),
									ImageTransparency = v6(0)
								})
							})
						})
					}
				),
				totalRewards = createElement("TextLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					),
					Position = v:map(function(p)
						return UDim2.fromScale(0.330516 + p / 10, 0.95192)
					end),
					RichText = true,
					Size = UDim2.fromScale(0.6, 0.035),
					Text = `Total Rewards: <b><font color="rgb(255,125,0)">{props.totalRewards}X</font></b>`,
					TextColor3 = Color3.new(1, 1, 1),
					TextScaled = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTransparency = v6(0)
				}),
				ApplyModifiers = createElement(GlowButton, {
					text = "Vote For Modifiers",
					color = Color3.fromRGB(83, 255, 83),
					Size = UDim2.fromScale(0.35, 0.055),
					Position = v:map(function(p)
						return UDim2.fromScale(0.785, 0.95 + p / 10)
					end),
					transparency = transparency,
					clicked = props.onApply
				}),
				close = createElement(IconButton, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.945, 0.04),
					Color = Color3.fromRGB(255, 74, 74),
					Clicked = props.onClose,
					Transparency = transparency
				}, {
					uIScale = React.createElement("UIScale", { Scale = 0.8 })
				})
			})
		}
	)
end

return memo(LobbyModifierSelector)