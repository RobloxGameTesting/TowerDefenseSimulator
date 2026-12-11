local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CharmPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CharmPreview)

local ConsumablePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.ConsumablePreview)

local ContentExpand = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.News.ContentExpand)
local CratePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.CratePreview)
local EmotePreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.EmotePreview)
local FlairPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.FlairPreview)
local Icons = require(ReplicatedStorage.Shared.Data.Icons)
local React = require(ReplicatedStorage.Shared.UI.React)

local StickerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.StickerPreview)
local TagPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TagPreview)
local TextLabel = require(ReplicatedStorage.Client.Interfaces.Components.TextLabel)
local TowerPreview = require(ReplicatedStorage.Client.Interfaces.Components.Previews.TowerPreview)

local useTransparencyModifier = require(ReplicatedStorage.Client.Interfaces.Hooks.useTransparencyModifier)

local Change = React.Change
local createElement = React.createElement
local useState = React.useState

local v = {
	charm = "Charms",
	Charms = "Charms",
	consumable = "Consumables",
	Consumables = "Consumables",
	crate = "Crates",
	Crates = "Crates",
	emote = "Emotes",
	Emotes = "Emotes",
	flair = "Flairs",
	Flairs = "Flairs",
	nametag = "Tags",
	skin = "Towers",
	sticker = "Stickers",
	Stickers = "Stickers",
	tag = "Tags",
	Tags = "Tags",
	tower = "Towers",
	Towers = "Towers",
	unit = "Units",
	Unit = "Units",
	Units = "Units"
}

local v2 = {
	["Air-Strike"] = true,
	Barricade = true,
	["Blizzard Bomb"] = true,
	["Molten Monster"] = true,
	Nuke = true,
	["Range Flag"] = true
}

local v3 = { ["Field Medic"] = true, Grenadier = true, Rifleman = true, ["Riot Guard"] = true }

local function trim(value: string) -- 2 equivalent calls inferred from this helper
	return string.gsub(value, "^%s*(.-)%s*$", "%1")
end

local function stripRichText(value: string) -- 1 equivalent call inferred from this helper
	return string.gsub(value, "<[^>]->", "")
end

local function getLevelLabel(key: string) -- 1 equivalent call inferred from this helper
	if string.find(key, "/") then
		return `Levels {key} Changes`
	end

	return `Level {key} Changes`
end

local function stripLevelFromPoint(item: string)
	local v4 = string.gsub(item, "^(%s*)<b>%s*[Ll]vl%.?%s*[%d/]+%s+([^<:]+):%s*</b>", "%1<b>%2:</b>", 1)

	local v5 = string.gsub(v4, "^(%s*)<b>%s*[Ll]v%.?%s*[%d/]+%s+([^<:]+):%s*</b>", "%1<b>%2:</b>", 1)

	local v6 = string.gsub(v5, "^(%s*)<b>%s*[Ll]v%.?%s*[%d/]+%s*</b>%s*([^:]+):", "%1<b>%2:</b>", 1)

	local v7 = string.gsub(v6, "^(%s*)<b>%s*[Ll]evel%s*[%d/]+%s+([^<:]+):%s*</b>", "%1<b>%2:</b>", 1)
	local v8 = string.gsub(v7, "^%s*[Ll]vl%.?%s*[%d/]+%s*:%s*", "", 1)
	local v9 = string.gsub(v8, "^%s*[Ll]vl%.?%s*[%d/]+%s+", "", 1)
	local v10 = string.gsub(v9, "^%s*[Ll]v%.?%s*[%d/]+%s*:%s*", "", 1)
	local v11 = string.gsub(v10, "^%s*[Ll]v%.?%s*[%d/]+%s+", "", 1)
	local v12 = string.gsub(v11, "^%s*[Ll]evel%s*[%d/]+%s*:%s*", "", 1)
	return (string.gsub(v12, "^%s*[Ll]evel%s*[%d/]+%s+", "", 1))
end

local function getLegacyItemData(subjectName: string?)
	if not subjectName then
		return {}
	end

	local displayName = trim(subjectName) -- inferred equivalent call
	local v4 = string.gsub(displayName, "%s+Rework$", "")
	local v5 = trim(string.gsub(v4, "%s*%b()", "")) -- inferred equivalent call

	local v6 = v2[v5] and "consumable" or "tower"
	local name = v3[v5] and "Mercenary Base" or v5

	local v7 = string.match(name, "^Golden%s+(.+)$")
	local skin

	if v7 and v6 == "tower" then
		name = v7
		skin = "Golden"
	end

	return { DisplayName = displayName, Name = name, Skin = skin, Type = v6 }
end

local function getUnitIcon(item: string?) -- 1 equivalent call inferred from this helper
	if item then
		return Icons.Units[item] or Icons.Units[item:gsub("_", " ")]
	end

	return nil
end

local function getImageFromIcon(icon) -- 1 equivalent call inferred from this helper
	if typeof(icon) == "number" then
		return `rbxassetid://{icon}`
	end

	return icon
end

local function getLevelFromPoint(item: string)
	local v4 = stripRichText(item) -- inferred equivalent call
	local v5 = string.match(v4, "[Ll]vl%.?%s*(%d+)")
		or string.match(v4, "[Ll]v%.?%s*(%d+)")
		or string.match(v4, "[Ll]evel%s*(%d+)")
	local v6 = string.match(v4, "[Ll]vl%.?%s*([%d/]+)")
		or string.match(v4, "[Ll]v%.?%s*([%d/]+)")
		or string.match(v4, "[Ll]evel%s*([%d/]+)")
	local v7

	if v5 then
		v7 = tonumber(v5)
	end

	return v7, v6
end

local function getLegacyChanges(points)
	local v4 = {}
	local v5 = {}
	local lines = {}

	for _, item in points do
		if typeof(item) ~= "string" then
			continue
		end

		local levelFromPoint, v6 = getLevelFromPoint(item)

		if levelFromPoint then
			local v7 = v6 or tostring(levelFromPoint)

			if not v4[v7] then
				v4[v7] = { Lines = {}, SortLevel = levelFromPoint }

				table.insert(v5, { Key = v7, SortLevel = levelFromPoint })
			end

			table.insert(v4[v7].Lines, stripLevelFromPoint(item))
		else
			table.insert(lines, item)
		end
	end

	table.sort(v5, function(a, b): boolean
		if a.SortLevel == b.SortLevel then
			return a.Key < b.Key
		end

		return a.SortLevel < b.SortLevel
	end)

	local legacyChanges = {}

	if #lines > 0 then
		table.insert(legacyChanges, { Title = "General Changes", Lines = lines })
	end

	for _, v6 in v5 do
		local v7 = { Title = getLevelLabel(v6.Key), Lines = v4[v6.Key].Lines } -- inferred equivalent call
		table.insert(legacyChanges, v7)
	end

	return legacyChanges
end

local function getInitialExpandListHeight(changes) -- 1 equivalent call inferred from this helper
	local count = #changes

	if count == 0 then
		return 0
	end

	return count * 28 + math.max(0, count - 1) * 16
end

local function getItemData(props) -- 1 equivalent call inferred from this helper
	return props.Item or props.ItemView or props.Preview or getLegacyItemData(props.SubjectName)
end

local function getDisplayName(data, p)
	return data.DisplayName or data.Name or data.Item or p.DisplayName or p.Name or "Item"
end

local function getPreview(itemData)
	if itemData.Preview and itemData.Preview.Type and itemData.Preview.Item then
		return itemData.Preview
	end

	local v4 = v[itemData.Type] or itemData.Type or "Towers"
	local item = itemData.Item or itemData.Name

	if item then
		return {
			Type = v4,
			Item = item,
			Skin = itemData.Skin or "Default",
			Icon = itemData.Icon or itemData.Image,
			Preview = itemData.PreviewData
		}
	end

	return nil
end

local function getChanges(data)
	return data.Changes or data.ExpandList or data.Content or data.Points and getLegacyChanges(data.Points) or {}
end

local function createPreviewElement(props, props2, transparency)
	local v4 = {
		AnchorPoint = props2.AnchorPoint or Vector2.new(0.5, 0.5),
		ImageTransparency = transparency,
		Position = props2.Position or UDim2.fromScale(0.5, 0.45),
		ScaleType = props2.ScaleType,
		Size = props2.Size or UDim2.fromScale(1.25, 1.25),
		Visible = props2.Visible,
		ZIndex = props2.ZIndex or 2
	}

	if props.Type == "Towers" then
		local clone = table.clone(v4)
		clone.skin = props.Skin or "Default"
		clone.tower = props.Item
		clone.icon = true
		return createElement(TowerPreview, clone)
	elseif props.Type == "Units" then
		local clone = table.clone(v4)
		clone.BackgroundTransparency = 1
		clone.Image = getImageFromIcon(props.Icon) or getUnitIcon(props.Item) or "" -- inferred equivalent call
		clone.ScaleType = props2.ScaleType or Enum.ScaleType.Fit
		return createElement("ImageLabel", clone)
	elseif props.Type == "Emotes" then
		local clone = table.clone(v4)
		clone.name = props.Item
		local playing

		if props2.playing == nil then
			if props2.Playing == nil then
				playing = false
			else
				playing = props2.Playing
			end
		else
			playing = props2.playing
		end

		clone.playing = playing

		return createElement(EmotePreview, clone)
	elseif props.Type == "Crates" then
		local clone = table.clone(v4)
		clone.name = props.Item
		clone.Size = props2.Size or UDim2.fromScale(1, 1)
		return createElement(CratePreview, clone)
	elseif props.Type == "Charms" then
		local clone = table.clone(v4)
		clone.name = props.Item
		local flat

		if props2.flat == nil then
			flat = props2.Flat == nil or props2.Flat
		else
			flat = props2.flat
		end

		clone.flat = flat
		local playing

		if props2.playing == nil then
			if props2.Playing == nil then
				playing = false
			else
				playing = props2.Playing
			end
		else
			playing = props2.playing
		end

		clone.playing = playing

		return createElement(CharmPreview, clone)
	elseif props.Type == "Stickers" then
		local clone = table.clone(v4)
		clone.name = props.Item
		clone.Size = props2.Size or UDim2.fromScale(1, 1)
		return createElement(StickerPreview, clone)
	elseif props.Type == "Consumables" then
		local clone = table.clone(v4)
		clone.name = props.Item
		clone.Size = props2.Size or UDim2.fromScale(1, 1)
		return createElement(ConsumablePreview, clone)
	elseif props.Type == "Tags" then
		local clone = table.clone(v4)
		clone.name = props.Item
		local playing

		if props2.playing == nil then
			if props2.Playing == nil then
				playing = false
			else
				playing = props2.Playing
			end
		else
			playing = props2.playing
		end

		clone.playing = playing

		return createElement(TagPreview, clone)
	else
		if props.Type ~= "Flairs" then
			return nil
		end

		local clone = table.clone(v4)
		clone.name = props.Item
		return createElement(FlairPreview, clone)
	end
end

return function(props)
	local itemData = getItemData(props) -- inferred equivalent call
	local changes = props.Changes
		or props.ExpandList
		or props.Content
		or props.Points and getLegacyChanges(props.Points)
		or {}
	local displayName = itemData.DisplayName
		or itemData.Name
		or itemData.Item
		or props.DisplayName
		or props.Name
		or "Item"

	local preview = getPreview(itemData)
	local paddingTop = props.PaddingTop or 16
	local paddingBottom = props.PaddingBottom or 32

	local state, setState = useState(getInitialExpandListHeight(changes)) -- inferred equivalent call
	local v4 = math.max(96, state) + paddingTop + paddingBottom

	local v5 = useTransparencyModifier(props.Transparency)
	local pageBreak = props.PageBreak ~= false

	local children = {}

	for k, change in changes do
		local v6 = typeof(change) ~= "table" and { Text = change } or change
		children[tostring(k)] = createElement(ContentExpand, {
			Content = v6.Content or v6.Lines or v6.Items or v6.Text,
			ContentBackgroundColor3 = v6.ContentBackgroundColor3,
			ContentBackgroundTransparency = v6.ContentBackgroundTransparency,
			DefaultExpanded = v6.DefaultExpanded,
			Expanded = v6.Expanded,
			GradientColor = v6.GradientColor,
			KeepExpanded = v6.KeepExpanded,
			LayoutOrder = v6.LayoutOrder or k,
			Text = v6.Text,
			Title = v6.Title or v6.Name or v6.Header,
			TitleFontWeight = v6.TitleFontWeight,
			TitleMaxTextSize = v6.TitleMaxTextSize,
			Transparency = props.Transparency
		})
	end

	local previewProps = itemData.PreviewProps or {}

	return createElement(
		"Frame",
		{
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = props.LayoutOrder,
			Size = UDim2.new(1, 0, 0, v4)
		},
		{
			itemView = createElement("TextButton", {
				Active = false,
				AutoButtonColor = false,
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Position = UDim2.new(0, 0, 0, paddingTop),
				Selectable = false,
				Size = UDim2.new(0.28, 0, 0, 96),
				Text = ""
			}, {
				preview = preview and createPreviewElement(preview, previewProps, props.Transparency),
				title = createElement(TextLabel, {
					AnchorPoint = Vector2.new(0.5, 0),
					FontWeight = "SemiBold",
					Position = UDim2.fromScale(0.5, 0.8),
					Size = UDim2.fromScale(0.95, 0.2),
					StrokeThickness = 2,
					Text = displayName,
					TextColor3 = Color3.fromRGB(255, 255, 255),
					TextScaled = true,
					TextWrapped = true,
					Transparency = props.Transparency,
					ZIndex = 3
				}, {
					uITextSizeConstraint = createElement("UITextSizeConstraint", {
						MaxTextSize = 24
					})
				})
			}),
			expandList = createElement(
				"Frame",
				{
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					Position = UDim2.new(0.3, 0, 0, paddingTop),
					Size = UDim2.new(0.7, 0, 0, state)
				},
				{
					uiListLayout = createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						Padding = UDim.new(0, 16),
						SortOrder = Enum.SortOrder.LayoutOrder,
						[Change.AbsoluteContentSize] = function(p)
							local y = math.ceil(p.AbsoluteContentSize.Y)

							if y ~= state then
								setState(y)
							end
						end
					}),
					contentExpands = createElement(React.Fragment, {}, children)
				}
			),
			pageBreak = pageBreak and createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = v5(0.8),
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, 0, 1, -8),
				Size = UDim2.new(1, 0, 0, 2)
			})
		}
	)
end