local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

local HotbarButton = require(ReplicatedStorage.Client.Interfaces.Universal.Components.Hotbar.HotbarButton)
local InventoryCategory = require(script.Parent.InventoryCategory)

local ItemController = require(ReplicatedStorage.Client.Interfaces.LegacyInterface.Controllers.ItemController)
local Network = require(ReplicatedStorage.Shared.UI.Network)

local PVPIntermissionStore = require(ReplicatedStorage.Client.Interfaces.Stores.Game.PVPIntermissionStore)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactCharm = require(ReplicatedStorage.Packages.ReactCharm)
local TeamMember = require(script.Parent.TeamMember)
local Math = require(ReplicatedStorage.Shared.Modules.Utils.math)
local useCache = require(ReplicatedStorage.Client.Interfaces.Hooks.useCache)
local useGameStateValue = require(ReplicatedStorage.Client.Interfaces.Hooks.useGameStateValue)

local usePlayerReplicatorValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePlayerReplicatorValue)
local usePropertyValue = require(ReplicatedStorage.Client.Interfaces.Hooks.usePropertyValue)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)
local useUpdateEffect = require(ReplicatedStorage.Client.Interfaces.Hooks.useUpdateEffect)

local Event = React.Event
local createElement = React.createElement

local LocalPlayer = Players.LocalPlayer

local colors = {
	[Enum2.SkinRarity.Common] = Color3.fromRGB(162, 162, 162),
	[Enum2.SkinRarity.Uncommon] = Color3.fromRGB(85, 255, 127),
	[Enum2.SkinRarity.Rare] = Color3.fromRGB(0, 170, 255),
	[Enum2.SkinRarity.Legendary] = Color3.fromRGB(170, 85, 255),
	[Enum2.SkinRarity.Golden] = Color3.fromRGB(255, 223, 0),
	[Enum2.SkinRarity.Exclusive] = Color3.fromRGB(255, 0, 0),
	[Enum2.SkinRarity.Event] = Color3.fromRGB(255, 0, 0)
}

local v = {
	Cooldown = true,
	Damage = true,
	Income = true,
	Range = true,
	SpawnTime = true
}

local channel = Network.Channel("Inventory")

return function()
	local equippedTroops = usePlayerReplicatorValue(
		LocalPlayer,
		useGameStateValue("GameMode") == "PVP" and "EquippedPVPTowers" or "EquippedTowers",
		{ "Scout" }
	)

	local v2 = ReactCharm.useSignalState(PVPIntermissionStore.getState)
	local v3 = usePropertyValue(ReplicatedStorage.State.PriceScale, "Value")
	local v4 = useCache("Inventory.Troops", {
		Scout = { Skin = "Default", Equipped = true, GoldenPerks = false }
	})

	local v5 = useGameStateValue("Teams", {
		[1] = Enum2.Team.Red,
		[99053014] = Enum2.Team.Red,
		[32345429] = Enum2.Team.Blue,
		[24941] = Enum2.Team.Blue
	})

	if GameState.IsModifierEnabled("Inflation") then
		v3 = math.round(v3 * 1.5)
	end

	local v6 = React.useMemo(function()
		local v6 = v5 or {}

		local result = {}
		local teamSizes = {}

		for _, v7 in Enum2.Team do
			result[v7] = {}
			teamSizes[v7] = 0
		end

		for _, v7 in v6 do
			teamSizes[v7] += 1
		end

		for k, v7 in v6 do
			local v8 = v7 == Enum2.Team.Red
			local idx = #result[v7] + 1

			table.insert(result[v7], createElement(TeamMember, {
				UserId = k,
				Size = UDim2.fromScale(
					1 / teamSizes[v7],
					Math.lerp(
						v8 and 0.4 or 0.5,
						v8 and 0.5 or 0.4,
						teamSizes[v7] == 1 and 1 or (idx - 1) / (teamSizes[v7] - 1)
					)
				),
				idx = idx
			}))
		end

		result.teamSizes = teamSizes

		return result
	end, { v5 })

	local v7 = useSound("InventoryOpen")
	local v8 = useSound("Unequip")
	local v9 = useSound("Hover")

	local scale, v10 = useSpring(1, 1, 40, true)

	local children = {}

	for i = 1, 4 do
		local v11 = equippedTroops[i]
		local v12 = {
			LayoutOrder = i,
			Icon = "",
			Ref = React.useRef(),
			Enabled = v2.Enabled,
			Selected = false,
			OnActivate = function() end,
			Level = 999
		}

		if v11 then
			local v13 = v4[v11]

			if v13 then
				local asset = Asset("Troops", v11, nil, "PVP")
				local asset2 = Asset("Troops", v11, v13.Skin)

				if asset and asset2 then
					local defaults = (v13.GoldenPerks and asset.Stats.Golden and asset.Stats.Golden or asset.Stats.Default).Defaults

					local v14 = (asset.Properties.SkinData or {})[v13.Skin]

					if defaults then
						local price = math.floor(defaults.Price * v3)

						if GameState.IsModifierEnabled("Inflation") then
							price = math.floor(price * 1.5)
						end

						v12.Name = v14 and v14.DisplayName or asset.Properties.DisplayName or v11

						v12.Description = "Tower Stats"
						local icon

						if v14 then
							icon = v14.Icon
						else
							icon = asset.Preview.Icon
						end

						v12.Icon = icon

						v12.Price = price
						v12.Color = v14 and v14.Rarity and colors[v14.Rarity] or colors[Enum2.SkinRarity.Common]

						function v12.OnActivate()
							channel:FireServer("Unequip", "PVPTower", v11)
						end

						v12.Selected = false

						v12.Stats = {}

						for k, default in defaults do
							if v[k] then
								v12.Stats[k] = default
							end
						end
					end
				end
			else
				warn(`No inventory entry for troop {v11} found`)
			end
		end

		table.insert(children, createElement(HotbarButton, v12))
	end

	useUpdateEffect(function()
		if v2.Enabled then
			v7()
		else
			v8()
		end
	end, { v2.Enabled })

	local v11 = React.useMemo(function()
		local subcategorize = ItemController:subcategorize("towers")

		local children2 = {}

		for k, v11 in subcategorize do
			children2[v11.name] = createElement(InventoryCategory, {
				Idx = k,
				Name = v11.name,
				Color = v11.color,
				Items = v11.items,
				EquippedTroops = equippedTroops
			})
		end

		return children2
	end, { equippedTroops })

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		BorderColor3 = Color3.fromRGB(0, 0, 0),
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.5, 0.7),
		Visible = v2.Enabled
	}, {
		frame = createElement("ImageLabel", {
			BackgroundColor3 = Color3.fromRGB(17, 17, 17),
			BackgroundTransparency = 0.25,
			BorderColor3 = Color3.fromRGB(0, 0, 0),
			BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1)
		}, {
			hotbarTower = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.35,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 0, 56),
				Size = UDim2.fromOffset(384, 104)
			}, {
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 16),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 12) }),
				content = React.createElement(React.Fragment, {}, children)
			}),
			troops = createElement("ScrollingFrame", {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BottomImage = "http://www.roblox.com/asset/?id=6275896591",
				CanvasSize = UDim2.new(),
				ElasticBehavior = Enum.ElasticBehavior.Never,
				MidImage = "http://www.roblox.com/asset/?id=6275893557",
				ScrollingDirection = Enum.ScrollingDirection.Y,
				TopImage = "http://www.roblox.com/asset/?id=6275890853",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 1),
				Selectable = false,
				Size = UDim2.new(1, -32, 1, -192)
			}, {
				content = React.createElement(React.Fragment, {}, v11),
				uIListLayout1 = createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder
				}),
				uIPadding = createElement("UIPadding", {
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
					PaddingTop = UDim.new(0, 8)
				})
			}),
			towersTitle = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(27, 42, 53),
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Position = UDim2.new(0.5, 0, 0, 176),
				Size = UDim2.new(0.5, 0, 0, 4)
			}, {
				uIGradient = createElement("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.5, 0),
						NumberSequenceKeypoint.new(1, 1)
					})
				}),
				streak = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.ExtraBold,
						Enum.FontStyle.Normal
					),
					Text = "Towers",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextSize = 28,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(1, 0, 0, 32)
				}, {
					uIStroke2 = createElement("UIStroke", { Thickness = 3 })
				})
			}),
			loadout = createElement("ImageButton", {
				Image = "http://www.roblox.com/asset/?id=8429088937",
				ImageColor3 = Color3.fromRGB(77, 231, 113),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(8, 8, 152, 32),
				AnchorPoint = Vector2.new(0.5, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, 0, 0, 16),
				Size = UDim2.fromOffset(256, 32)
			}, {
				value = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = "Team #1",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextSize = 14,
					TextWrapped = true,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromScale(1, 0.7)
				}, {
					uIStroke3 = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
				}),
				abilityOptions = createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(9, 9, 9),
					BackgroundTransparency = 0.2,
					Position = UDim2.new(0.5, 0, 0, -8),
					Size = UDim2.fromScale(1, 0),
					Visible = false
				}, {
					uIListLayout2 = createElement("UIListLayout", {
						Padding = UDim.new(0, 8),
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder
					}),
					textButton = createElement("TextButton", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Call To Arms",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 22,
						BackgroundColor3 = Color3.fromRGB(85, 170, 255),
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 32)
					}, {
						textStroke = createElement("UIStroke", {
							Color = Color3.fromRGB(38, 38, 38),
							Thickness = 2,
							Transparency = 0.5
						})
					}),
					uIPadding1 = createElement("UIPadding", {
						PaddingBottom = UDim.new(0, 8),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
						PaddingTop = UDim.new(0, 8)
					}),
					textButton1 = createElement("TextButton", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Medic Heal",
						TextColor3 = Color3.fromRGB(223, 223, 223),
						TextSize = 22,
						BackgroundColor3 = Color3.fromRGB(56, 56, 56),
						BackgroundTransparency = 0.2,
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 32)
					}, {
						textStroke1 = createElement("UIStroke", {
							Color = Color3.fromRGB(38, 38, 38),
							Thickness = 2,
							Transparency = 0.5
						})
					}),
					uIStroke4 = createElement("UIStroke", {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Color = Color3.fromRGB(157, 157, 157),
						LineJoinMode = Enum.LineJoinMode.Bevel,
						Thickness = 2
					}),
					title = createElement("TextLabel", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Heavy,
							Enum.FontStyle.Normal
						),
						Text = "Set Priority",
						TextColor3 = Color3.fromRGB(255, 255, 255),
						TextSize = 16,
						TextStrokeTransparency = 0,
						TextWrapped = true,
						BackgroundColor3 = Color3.fromRGB(255, 255, 255),
						BackgroundTransparency = 1,
						LayoutOrder = -1,
						Size = UDim2.fromOffset(200, 20)
					}),
					textButton2 = createElement("TextButton", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Swarmer's Throw",
						TextColor3 = Color3.fromRGB(223, 223, 223),
						TextSize = 22,
						BackgroundColor3 = Color3.fromRGB(56, 56, 56),
						BackgroundTransparency = 0.2,
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 32)
					}, {
						textStroke2 = createElement("UIStroke", {
							Color = Color3.fromRGB(38, 38, 38),
							Thickness = 2,
							Transparency = 0.5
						})
					}),
					textButton3 = createElement("TextButton", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Mega Brap",
						TextColor3 = Color3.fromRGB(223, 223, 223),
						TextSize = 22,
						BackgroundColor3 = Color3.fromRGB(56, 56, 56),
						BackgroundTransparency = 0.2,
						LayoutOrder = 1,
						Size = UDim2.new(1, 0, 0, 32)
					}, {
						textStroke3 = createElement("UIStroke", {
							Color = Color3.fromRGB(38, 38, 38),
							Thickness = 2,
							Transparency = 0.5
						})
					}),
					textButton4 = createElement("TextButton", {
						FontFace = Font.new(
							"rbxasset://fonts/families/GothamSSm.json",
							Enum.FontWeight.Bold,
							Enum.FontStyle.Normal
						),
						Text = "Automatic",
						TextColor3 = Color3.fromRGB(134, 182, 255),
						TextSize = 22,
						BackgroundColor3 = Color3.fromRGB(56, 56, 56),
						BackgroundTransparency = 0.2,
						Size = UDim2.new(1, 0, 0, 32)
					}, {
						textStroke4 = createElement("UIStroke", {
							Color = Color3.fromRGB(38, 38, 38),
							Thickness = 2,
							Transparency = 0.5
						})
					})
				})
			}),
			uICorner3 = createElement("UICorner"),
			dropShadow = createElement("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=9239716855",
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(14, 14, 64, 24),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, 14, 1, 14),
				ZIndex = -1
			}),
			versus = createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Size = UDim2.new(1, 0, 0, 167),
				ZIndex = -1
			}, {
				uIGradient1 = createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 170, 255))
					}),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.15, 0.75),
						NumberSequenceKeypoint.new(0.3, 1),
						NumberSequenceKeypoint.new(0.5, 1),
						NumberSequenceKeypoint.new(0.7, 1),
						NumberSequenceKeypoint.new(0.85, 0.75),
						NumberSequenceKeypoint.new(1, 0)
					})
				}),
				redTeam = createElement("ImageLabel", {
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Size = UDim2.fromScale(0.3, 1),
					ClipsDescendants = true
				}, {
					list = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(-(v6.teamSizes[Enum2.Team.Red] * 0.1), 0)
					}),
					content = React.createElement(React.Fragment, {}, v6[Enum2.Team.Red])
				}),
				blueTeam = createElement("ImageLabel", {
					AnchorPoint = Vector2.new(1, 0),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(1, 0),
					Size = UDim2.fromScale(0.3, 1),
					ClipsDescendants = true
				}, {
					list = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Bottom,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(-(v6.teamSizes[Enum2.Team.Blue] * 0.1), 0)
					}),
					content = React.createElement(React.Fragment, {}, v6[Enum2.Team.Blue])
				}),
				uICorner4 = createElement("UICorner")
			}),
			title1 = createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, -8),
				Size = UDim2.fromOffset(256, 28)
			}, {
				textLabel2 = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Bold,
						Enum.FontStyle.Normal
					),
					Text = "10 Slot Tickets",
					TextColor3 = Color3.fromRGB(255, 170, 0),
					TextScaled = true,
					TextSize = 30,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.55, 0.5),
					Size = UDim2.fromScale(0.7, 0.8)
				}, {
					uIStroke5 = createElement("UIStroke", {
						Color = Color3.fromRGB(74, 23, 23),
						Thickness = 2
					}),
					uIGradient2 = createElement("UIGradient", {
						Color = ColorSequence.new({
							ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 255, 255)),
							ColorSequenceKeypoint.new(0.601, Color3.fromRGB(235, 235, 235)),
							ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 235))
						}),
						Rotation = 90
					})
				}),
				imageLabel = createElement("ImageLabel", {
					Image = "rbxassetid://17447487817",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					BorderColor3 = Color3.fromRGB(0, 0, 0),
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.1, 0.5),
					Size = UDim2.fromScale(0.2, 1)
				}, {
					uIAspectRatioConstraint = createElement("UIAspectRatioConstraint")
				})
			}),
			leave = createElement("TextButton", {
				Text = "",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				LayoutOrder = 6,
				Position = UDim2.fromScale(1, 0),
				Selectable = false,
				Size = UDim2.fromOffset(44, 44),
				[Event.MouseButton1Click] = function()
					PVPIntermissionStore.setEnabled(false)
				end,
				[Event.MouseButton1Down] = function()
					v10(0.9)
				end,
				[Event.MouseEnter] = function()
					v9()
					v10(1.1)
				end,
				[Event.MouseLeave] = function()
					v10(1)
				end,
				[Event.MouseButton1Up] = function()
					v10(1)
				end
			}, {
				scale = createElement("UIScale", { Scale = scale }),
				content = createElement(
					"Frame",
					{
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = Color3.fromRGB(255, 60, 60),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(1, 1)
					},
					{
						uICorner5 = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
						uIStroke6 = createElement("UIStroke", {
							ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
							Color = Color3.fromRGB(168, 58, 58),
							Thickness = 2
						}),
						icon2 = createElement("ImageLabel", {
							Image = "http://www.roblox.com/asset/?id=9674219565",
							ImageColor3 = Color3.fromRGB(235, 235, 235),
							ScaleType = Enum.ScaleType.Fit,
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundColor3 = Color3.fromRGB(255, 255, 255),
							BackgroundTransparency = 1,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromOffset(24, 24)
						}, {
							uIAspectRatioConstraint1 = createElement("UIAspectRatioConstraint")
						})
					}
				)
			})
		})
	})
end