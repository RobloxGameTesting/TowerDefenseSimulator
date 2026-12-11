local ContextActionService = game:GetService("ContextActionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
local tbl = require(ReplicatedStorage.Shared.Modules.Utils.table)

local KeyCode = require(ReplicatedStorage.Shared.Modules.KeyCode)
local TowerAbilities = require(ReplicatedStorage.Shared.Data.SharedData.TowerAbilities)

local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement
local createContext = React.createContext
local useContext = React.useContext
local useEffect = React.useEffect
local useRef = React.useRef
local Event = React.Event

local context = createContext({})
local clone = tbl.clone(TowerAbilities)
tbl.insert(clone, 1, "Automatic")

local function useKeybindUpdate(fn, fn2)
	local v = useContext(context)
	local v2 = useRef({})

	useEffect(function()
		return function()
			if v.current == v2.current then
				ContextActionService:UnbindAction("UPDATE_KEYBIND")
			end

			if fn2 then
				fn2()
			end
		end
	end, {})

	return function()
		if v.current == v2.current then
			return
		end

		if v.cancel then
			v.cancel()
			v.cancel = nil
		end

		v.current = v2.current
		v.cancel = fn2

		ContextActionService:UnbindAction("UPDATE_KEYBIND")
		ContextActionService:BindAction("UPDATE_KEYBIND", function(_, _, p)
			if p.KeyCode == Enum.KeyCode.Unknown then
				return
			end

			if p.UserInputState ~= Enum.UserInputState.End then
				return Enum.ContextActionResult.Sink
			end

			ContextActionService:UnbindAction("UPDATE_KEYBIND")
			v.current = nil
			v.cancel = nil

			if fn then
				fn(p)
			end

			return Enum.ContextActionResult.Sink
		end, false, Enum.UserInputType.Keyboard)
	end
end

local function hasKeyCode(items, p)
	for k, item in pairs(items) do
		if item == p.Name then
			return true, k
		end
	end

	return false
end

return function(props)
	local value = props.Value or {}
	local values = value.Values or {}
	local updateSetting = value.UpdateSetting

	local v, _, v2 = useSpring(0, 1, 10, true)

	local v3 = useSound("Click")
	local v4 = useSound("Equip")

	local v5, v6 = React.useBinding("")

	local v7 = useKeybindUpdate(function(p)
		local keyCode = p.KeyCode
		local v7 = nil
		local flag = true
		local flag2

		for k, value2 in pairs(values) do
			if value2 == keyCode.Name then
				flag2 = true
				v7 = k
				flag = false
				break
			end
		end

		if flag then
			flag2 = false
		end

		v6("")

		if v7 and v7 == value.Name then
			v4()
		elseif flag2 then
			Notification.Create({
				Text = string.format("Keybind already in use by %q", v7),
				Color = Color3.fromRGB(255, 0, 0)
			})

			v2(1)
		else
			updateSetting(value.Name, p.KeyCode.Name)
			v4()
		end
	end, function()
		v6("")
	end)

	return createElement(
		"Frame",
		{
			LayoutOrder = props.LayoutOrder,
			BackgroundColor3 = Color3.fromRGB(121, 121, 121),
			BackgroundTransparency = 0,
			Size = UDim2.new(0.5, 0, 0, 64)
		},
		{
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			title = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = props.Title,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				AnchorPoint = Vector2.new(0, 0.5),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BackgroundTransparency = 1,
				Position = UDim2.new(0, 16, 0.5, 0),
				Size = UDim2.new(1, -176, 0, 28)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			}),
			keybind = createElement("TextButton", {
				Text = "",
				AnchorPoint = Vector2.new(1, 0.5),
				BackgroundColor3 = Color3.fromRGB(63, 63, 63),
				Position = props.KeybindOffset or UDim2.new(1, -16, 0.5, 0),
				Selectable = false,
				Size = UDim2.fromOffset(112, 48),
				[Event.MouseButton1Up] = function()
					v6("...")
					v3()
					v7()
				end
			}, {
				uIStroke1 = createElement("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = v:map(function(p)
						return Color3.fromRGB(189, 189, 189):Lerp(Color3.new(1, 0, 0), p)
					end),
					LineJoinMode = Enum.LineJoinMode.Bevel,
					Thickness = 2
				}),
				bind = createElement("TextLabel", {
					FontFace = Font.new(
						"rbxasset://fonts/families/GothamSSm.json",
						Enum.FontWeight.Heavy,
						Enum.FontStyle.Normal
					),
					Text = v5:map(function(p)
						return (p == "" or not p) and (value.Current and KeyCode(value.Current) or "") or p
					end),
					TextColor3 = Color3.fromRGB(156, 156, 156),
					TextSize = 20,
					AnchorPoint = Vector2.new(0.5, 0.5),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundColor3 = v:map(function(p)
						return Color3.new(1, 1, 1):Lerp(Color3.new(1, 0, 0), p)
					end),
					BackgroundTransparency = v5:map(function(p): number
						return if p == "..." then 1 else 0
					end),
					BorderColor3 = Color3.fromRGB(27, 42, 53),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(0, 32),
					ZIndex = 3
				}, {
					uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
					uIStroke2 = createElement("UIStroke", {
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
						Transparency = v5:map(function(p): number
							if p == "..." then
								return 1
							end

							return 0
						end),
						Color = v:map(function(p)
							return Color3.fromRGB(156, 156, 156):Lerp(Color3.fromRGB(168, 58, 58), p)
						end)
					}),
					uIPadding = createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 16),
						PaddingRight = UDim.new(0, 16)
					})
				})
			}),
			children = React.createElement(React.Fragment, {}, props.children or {})
		}
	)
end