local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Properties = require(ReplicatedStorage.Client.Controllers.Shared.SettingsController.Modules.Game.Properties)
local SettingTypes = Properties.SettingTypes
local SettingOrder = Properties.SettingOrder

local useFFlag = require(ReplicatedStorage.Client.Interfaces.Hooks.useFFlag)
local useScale = require(ReplicatedStorage.Client.Interfaces.Hooks.useScale)

local AbilityKeybind = require(script.AbilityKeybind)
local Button = require(ReplicatedStorage.Client.Interfaces.Components.Button)
local IconButton = require(ReplicatedStorage.Client.Interfaces.Components.IconButton)
local Keybind = require(script.Keybind)
local Keybinds = require(script.Keybinds)
local Prompt = require(ReplicatedStorage.Client.Interfaces.Components.Prompt)
local Setting = require(script.Setting)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef

local function group(settingTypes)
	local result = {}
	local v = {}

	local v2 = { name = "Unknown", children = {} }
	v[v2.name] = v2
	table.insert(result, v2)

	for k, item in settingTypes do
		local group2 = item.Group or "Unknown"
		local v3 = v[group2]

		if not v3 then
			v3 = { name = group2, children = {} }
			v[group2] = v3
			table.insert(result, v3)
		end

		table.insert(v3.children, { k, item })
	end

	for _, v3 in result do
		table.sort(v3.children, function(a, b): boolean
			local index = table.find(SettingOrder, a[1])
			local index2 = table.find(SettingOrder, b[1])

			if index and index2 then
				return index < index2
			end

			if index then
				return true
			end

			return not index2 and a.name < b.name
		end)
	end

	return result
end

local function categorize(p: string, items)
	local result = {}

	for k, item in items do
		if item.Category == p then
			result[k] = item
		end
	end

	return result
end

local function Window(props)
	local scale = props.Scale or 1
	local sections = props.Sections or {}

	local section = props.Section
	local setSection = props.SetSection

	local v = section or sections[1]

	local ref = useRef()
	local state, setState = useState(0)

	useEffect(function()
		if not ref then
			return
		end

		local current = ref.current
		local absoluteContentSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			setState(current.AbsoluteContentSize.Y)
		end)

		setState(current.AbsoluteContentSize.Y)

		return function()
			absoluteContentSizeChangedConnection:Disconnect()
		end
	end, { ref })

	local children = {}

	for k, section2 in sections do
		children[section2] = createElement(Button, {
			Text = section2,
			LayoutOrder = k,
			Size = UDim2.new(1 / #sections, -5, 0, 44),
			Color = v == section2 and Color3.fromRGB(109, 243, 72) or Color3.fromRGB(135, 135, 135),
			Clicked = function()
				if setSection then
					setSection(section2)
				end
			end
		})
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(9, 9, 9),
		BackgroundTransparency = 0.2,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(864, 502),
		Visible = props.Visible
	}, {
		uICorner = createElement("UICorner"),
		uiScale = createElement("UIScale", { Scale = scale }),
		dropShadow = createElement("ImageLabel", {
			Image = "rbxassetid://9239716855",
			ImageTransparency = 0.2,
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(14, 14, 64, 24),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.new(1, 14, 1, 14),
			ZIndex = -1
		}),
		navigation = createElement(
			"Frame",
			{
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(10, 0),
				Size = UDim2.new(1, -20, 0, 64)
			},
			{
				uIListLayout = createElement("UIListLayout", {
					Padding = UDim.new(0, 10),
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center
				}),
				buttons = createElement("Frame", {
					Size = UDim2.new(1, -55, 1, 0),
					BackgroundTransparency = 1
				}, {
					uIListLayout = createElement("UIListLayout", {
						Padding = UDim.new(0, 8),
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center
					}),
					content = React.createElement(React.Fragment, {}, children),
					leave = createElement(IconButton, {
						AnchorPoint = Vector2.new(0, 0.5),
						Size = UDim2.fromOffset(44, 44),
						Position = UDim2.new(0, 10, 0.5, 0),
						Color = Color3.fromRGB(255, 60, 60),
						Clicked = props.Leave,
						LayoutOrder = 10
					})
				})
			}
		),
		scrollingFrame = createElement("ScrollingFrame", {
			CanvasSize = UDim2.new(0, 0, 0, state * (1 / scale) + 10),
			ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
			ScrollBarThickness = 8,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			AnchorPoint = Vector2.new(0.5, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 0, 64),
			Size = UDim2.new(1, 0, 1, -72)
		}, {
			uIListLayout1 = createElement("UIListLayout", {
				Padding = UDim.new(0, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
				ref = ref
			}),
			uIPadding = createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 8),
				PaddingLeft = UDim.new(0, 8),
				PaddingRight = UDim.new(0, 8),
				PaddingTop = UDim.new(0, 8)
			}),
			children = React.createElement(React.Fragment, {}, props.children or {})
		})
	})
end

local function WindowSection(props)
	local layout

	if props.UseGrid == true then
		layout = createElement("UIGridLayout", {
			CellPadding = UDim2.fromOffset(8, 8),
			CellSize = UDim2.new(0.5, -8, 0, 80),
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	else
		layout = createElement("UIListLayout", {
			Padding = UDim.new(0, 8),
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			SortOrder = Enum.SortOrder.LayoutOrder
		})
	end

	local v = {
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		LayoutOrder = props.LayoutOrder or 2,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0)
	}
	local title

	if props.Title then
		title = createElement("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal),
			Text = props.Title,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 24,
			TextXAlignment = Enum.TextXAlignment.Left,
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.new(0, 8, 0.5, 0),
			Size = UDim2.new(1, 0, 0, 25)
		}, {
			divider = createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(121, 121, 121),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, 2),
				Size = UDim2.new(0.9, 0, 0, 2)
			})
		}) or nil
	end

	return createElement("Frame", v, {
		title = title,
		layout = layout,
		children = React.createElement(React.Fragment, {}, props.children or {})
	})
end

return function(props)
	local scale = useScale(1.5)
	local v = useScale(1)

	local v2 = useFFlag("tower_pets.enabled", false, {
		enabled = props.Visible ~= false
	})

	local v3 = useFFlag("shop.subscriptions", false, {
		enabled = props.Visible ~= false
	})

	local state, setState = useState("Gameplay")
	local state2, setState2 = useState(false)
	local settingTypes = {}
	local v4 = v2 and v3
	local children = {}

	for k, settingType in SettingTypes do
		if settingType.Category == state then
			settingTypes[k] = settingType
		end
	end

	local v5 = state == "Keybinds"
	local settings = props.Settings or {}
	local updateSetting = props.UpdateSetting or function(_: string, _) end

	for k, v6 in group(settingTypes) do
		local children2 = {}
		local useGrid = true

		if #v6.children == 0 then
			continue
		end

		for k2, list in v6.children do
			local name, properties = unpack(list)
			local kind = properties.Type

			local current = settings[name]

			if current == nil then
				current = properties.Default
			end

			if name == "Show Tower Pets" or name == "Equip Tower Pets" then
				if not v4 then
					continue
				end
			elseif name == "Low Quality Paths" then
				continue
			end

			if kind ~= "Switch" and kind ~= "AutoSkip" and kind ~= "EquipTowerPets" and kind ~= "SkillsEnabled" then
				useGrid = false
			end

			local v7

			if kind == "AbilityHotkey" then
				v7 = AbilityKeybind
			else
				v7 = if kind == "Hotkey" then Keybind else Setting
			end

			children2[name] = createElement(v7, {
				Size = UDim2.new(1, -10, 0, 80),
				Title = properties.DisplayName or name,
				Description = properties.Description or "Unknown...",
				Icon = properties.Icon or 2119177887,
				Ability = kind == "AbilityHotkey",
				LayoutOrder = k2,
				Value = {
					Name = name,
					Type = properties.Type,
					Properties = properties,
					Current = current,
					Values = settings,
					UpdateSetting = updateSetting
				}
			})
		end

		local name = v6.name

		if not next(children2) then
			continue
		end

		local title

		if name ~= "Unknown" then
			title = v6.name or nil
		end

		children[name] = createElement(v5 and Keybinds or WindowSection, {
			Title = title,
			UseGrid = useGrid,
			LayoutOrder = name == "Abilities" and 9 or name == "Unknown" and -1 or k
		}, {
			children = React.createElement(React.Fragment, {}, children2)
		})
	end

	if v5 then
		children["Reset Keybinds"] = createElement(
			"Frame",
			{ Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1, LayoutOrder = 10 },
			{
				button = createElement(Button, {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.fromScale(0.5, 1),
					Size = UDim2.new(0, 250, 1, -10),
					Color = Color3.fromRGB(255, 60, 60),
					Text = "Reset Keybinds",
					Clicked = function()
						setState2(true)
					end
				})
			}
		)
	end

	return React.createElement(React.Fragment, {}, {
		prompt = createElement(Prompt, {
			Icon = 13316489936,
			Title = "Reset Keybinds",
			Description = "Would you like to reset all keybinds to their default values?",
			Visible = state2,
			SetVisible = setState2
		}, {
			yes = createElement(Button, {
				Text = "Yes",
				TextFontSize = math.floor(24 * v),
				Size = UDim2.fromOffset(220 * v, 44 * v),
				Clicked = function()
					setState2(false)

					if not state2 then
						return
					end

					for _, v6 in group(settingTypes) do
						for _, list in v6.children do
							local v7, v8 = unpack(list)

							if v8.Type == "Hotkey" then
								updateSetting(v7, v8.Default)
							end
						end
					end
				end
			}),
			no = createElement(Button, {
				Text = "No",
				TextFontSize = math.floor(24 * v),
				Size = UDim2.fromOffset(220 * v, 44 * v),
				Color = Color3.fromRGB(255, 60, 60),
				Clicked = function()
					setState2(false)
				end
			})
		}),
		window = createElement(Window, {
			Visible = not state2 and props.Visible,
			Leave = props.Close,
			Sections = {
				"Gameplay",
				"Graphics",
				"Sound",
				UserInputService.KeyboardEnabled and "Keybinds" or nil
			},
			SetSection = setState,
			Section = state,
			Scale = scale
		}, {
			content = React.createElement(React.Fragment, {}, children)
		})
	})
end