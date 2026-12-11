local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local React = require(ReplicatedStorage.Shared.UI.React)
local useSound = require(ReplicatedStorage.Client.Interfaces.Hooks.useSound)
local useSpring = require(ReplicatedStorage.Client.Interfaces.Hooks.useSpring)

local createElement = React.createElement

local Event = React.Event

return function(props)
	local image = React.useMemo(function()
		local asset = Asset("Troops", props.Name)

		local default = (asset.Properties.SkinData or {}).Default

		return if default then default.Icon else asset.Preview.Icon
	end, { props.Name })

	local v, v2 = useSpring(props.Locked and 1 or 0, 1, 40, true)
	local v3, v4 = useSpring(props.Equipped and 1 or 0, 1, 40, true)
	local v5, v6 = useSpring(0, 1, 40, true)

	local v7 = useSound("Equip")
	local v8 = useSound("Unequip")
	local v9 = useSound("HoverHotbar")

	React.useEffect(function()
		v2(props.Locked and 1 or 0)
		v4(props.Equipped and 1 or 0)
	end, { props.Locked, props.Equipped })

	return createElement("ImageButton", {
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		Selectable = false,
		Size = UDim2.fromOffset(100, 100),
		[Event.MouseEnter] = function()
			if props.Locked then
				return
			end

			v9()
			v6(1)
		end,
		[Event.MouseLeave] = function()
			v6(0)
		end,
		[Event.MouseButton1Click] = function()
			if props.Locked then
				return
			end

			if props.Equipped then
				v8()
			else
				v7()
			end

			props.OnClick()
		end
	}, {
		interior = createElement("Frame", {
			BackgroundTransparency = 1,
			Size = v5:map(function(p)
				return UDim2.fromScale(1, 1):Lerp(UDim2.fromScale(1.1, 1.1), p)
			end),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5)
		}, {
			uICorner = createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			icon = createElement("ImageLabel", {
				Image = image,
				ImageColor3 = v:map(function(p)
					return Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(58, 58, 58), p)
				end),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(136, 136)
			}),
			background = createElement("ImageLabel", {
				Image = "http://www.roblox.com/asset/?id=8418173081",
				ImageColor3 = Color3.fromRGB(67, 67, 67),
				ScaleType = Enum.ScaleType.Slice,
				SliceCenter = Rect.new(10, 10, 90, 90),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.new(1, -10, 1, -10),
				ZIndex = 0
			}),
			states = createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(20, 20)
			}, {
				equipped = createElement("ImageLabel", {
					Image = "http://www.roblox.com/asset/?id=8418292821",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					Size = v3:map(function(p)
						return UDim2.fromScale(0.5, 0.5):Lerp(UDim2.fromScale(1, 1), p)
					end),
					ImageTransparency = v3:map(function(p)
						return 1 - p
					end)
				}),
				locked = createElement("ImageLabel", {
					Image = "http://www.roblox.com/asset/?id=8418293221",
					BackgroundColor3 = Color3.fromRGB(255, 255, 255),
					BackgroundTransparency = 1,
					ImageTransparency = v:map(function(p)
						return 1 - p
					end),
					Size = UDim2.fromScale(1, 1)
				})
			}),
			textLabel = createElement("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				Text = props.Name,
				TextColor3 = v:map(function(p)
					return Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(154, 127, 127), p)
				end),
				TextSize = 22,
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0, 1),
				ZIndex = 2,
				Size = UDim2.new(1, 0, 0, 20)
			}, {
				uIStroke = createElement("UIStroke", { Thickness = 2, Transparency = 0.5 })
			})
		})
	})
end