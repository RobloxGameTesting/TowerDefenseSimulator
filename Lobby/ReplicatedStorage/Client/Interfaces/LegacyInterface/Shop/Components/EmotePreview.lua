local Elements = require(script.Parent.Elements)
local Fusion = require(game.ReplicatedStorage.Shared.UI.Fusion)
local value = Fusion.Value
local Hydrate = Fusion.Hydrate
local Children = Fusion.Children
local Spring = Fusion.Spring
local Computed = Fusion.Computed
local OnEvent = Fusion.OnEvent
local New = Fusion.New

local Emote = Elements.Emote

local ItemPreview2 = require(script.Parent.Parent.Parent.Components.ItemPreview)
ItemPreview = ItemPreview2
local Button2 = require(script.Parent.Parent.Parent.Components.Button)
Button = Button2

local function addUDim2(udim, udim2) -- 1 equivalent call inferred from this helper
	return UDim2.new(
		udim.X.Scale + udim2.X.Scale,
		udim.X.Offset + udim2.X.Offset,
		udim.Y.Scale + udim2.Y.Scale,
		udim.Y.Offset + udim2.Y.Offset
	)
end

return function(props)
	local clone = Emote:Clone()
	local visible = props.Visible or value(true)

	local computed = Computed(function()
		local udim = UDim2.fromScale(0.5, 0.55)

		if not (visible:get() and udim) then
			udim = addUDim2(udim, UDim2.fromOffset(40, 0)) -- inferred equivalent call
		end

		return udim
	end)

	local clicking = props.Clicking or value(false)
	local hovering = props.Hovering or value(false)

	return Hydrate(clone)({
		Size = props.Size,
		Position = props.Position,
		AnchorPoint = props.AnchorPoint,
		Color = props.Color,
		[OnEvent("MouseEnter")] = function()
			hovering:set(true)
		end,
		[OnEvent("MouseLeave")] = function()
			hovering:set(false)
		end,
		[OnEvent("MouseButton1Down")] = function()
			clicking:set(true)
		end,
		[OnEvent("MouseButton1Up")] = function()
			clicking:set(false)

			if props.Clicked then
				props.Clicked()
			end
		end,
		[Children] = {
			Hydrate(clone.Title)({
				Text = props.Name,
				Visible = props.Name ~= nil
			}),
			Hydrate(clone.Credit)({
				Visible = props.Creator ~= nil,
				[Children] = { Hydrate(clone.Credit.Value)({ Text = props.Creator }) }
			}),
			Hydrate(clone.Glow)({ Visible = props.Glow }),
			New("Frame")({
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ClipsDescendants = true,
				[Children] = { ItemPreview({
						Size = UDim2.fromScale(3, 1.2),
						Position = Spring(computed, 10, 0.6),
						AnchorPoint = Vector2.new(0.5, 0.5),
						Visible = props.Visible,
						Preview = value({ Type = "Emotes", Item = props.Name })
					}) }
			}),
			props[Children]
		}
	})
end