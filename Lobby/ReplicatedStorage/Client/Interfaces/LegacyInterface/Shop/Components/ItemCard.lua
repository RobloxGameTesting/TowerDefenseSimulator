local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local Spring = Fusion.Spring
local New = Fusion.New

local TowerSkin = Elements.TowerSkin

local ItemPreview2 = require(script.Parent.Parent.Parent.Components.ItemPreview)
ItemPreview = ItemPreview2

Controllers = script.Parent.Parent.Parent.Controllers
local ItemController2 = require(Controllers.ItemController)
ItemController = ItemController2

local function addUDim2(udim, udim2) -- 1 equivalent call inferred from this helper
	return UDim2.new(
		udim.X.Scale + udim2.X.Scale,
		udim.X.Offset + udim2.X.Offset,
		udim.Y.Scale + udim2.Y.Scale,
		udim.Y.Offset + udim2.Y.Offset
	)
end

return function(props)
	local clone = TowerSkin:Clone()
	local visible = props.Visible or value(true)

	local computed = Computed(function()
		local udim = UDim2.fromScale(0.5, 0.55)

		if not (visible:get() and udim) then
			udim = addUDim2(udim, UDim2.fromOffset(40, 0)) -- inferred equivalent call
		end

		return udim
	end)

	return Hydrate(clone)({
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		ImageColor3 = props.RarityColor,
		Color = props.Color,
		[OnEvent("MouseEnter")] = props.MouseEnter,
		[OnEvent("MouseLeave")] = props.MouseLeave,
		[OnEvent("Activated")] = props.Clicked,
		[OnEvent("MouseButton1Down")] = props.MouseDown,
		[OnEvent("MouseButton1Up")] = function()
			if props.MouseUp then
				props.MouseUp()
			end

			if props.Clicked then
				props.Clicked()
			end
		end,
		[Children] = {
			Hydrate(clone.TowerName)({
				ZIndex = 10,
				Visible = props.Name ~= nil,
				Text = Computed(function()
					local v = ""

					if props.Name ~= nil then
						if typeof(props.Name) == "string" then
							v = props.Name
						elseif props.Name:get() ~= nil then
							v = props.Name:get()
						end
					end

					return string.upper(v)
				end)
			}),
			Hydrate(clone.SkinName)({
				Text = props.Skin or "",
				Visible = props.Skin ~= nil,
				ZIndex = 10
			}),
			Hydrate(clone.Rarity)({
				Visible = props.Rarity ~= nil,
				ZIndex = 10,
				[Children] = { Hydrate(clone.Rarity.Value)({
						Text = props.Rarity,
						TextColor3 = props.TextColor
					}) }
			}),
			Hydrate(clone.Glow)({
				Visible = props.Glow or false
			}),
			New("Frame")({
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ClipsDescendants = true,
				[Children] = { ItemPreview({
						Visible = props.Visible,
						Preview = props.Preview,
						CameraOffset = props.CameraOffset,
						Size = props.PreviewSize or UDim2.fromScale(3, 1.2),
						Position = Spring(computed, 10, 0.6),
						AnchorPoint = Vector2.new(0.5, 0.5)
					}) }
			}),
			props[Children]
		}
	})
end