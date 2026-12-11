local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)

local v = {}

local function createHighlight(data) -- 1 equivalent call inferred from this helper
	return Create("Highlight", {
		Name = "Highlight",
		FillColor = data.fillColor,
		FillTransparency = data.fillTransparency or 1,
		OutlineColor = data.strokeColor,
		OutlineTransparency = data.strokeTransparency or 1,
		DepthMode = data.depthMode
	})
end

local function registerGroup(item)
	assert(v[item.name] == nil, `HighlightGroup with name "{item.name}" already exists.`)

	local v2 = Create("Model", { Name = `Highlight:{item.name}` })
	local highlight = createHighlight(item) -- inferred equivalent call
	highlight.Adornee = v2
	highlight.Parent = v2

	v[item.name] = { highlight = highlight, model = v2 }
end

local HighlightUtil = {}
HighlightUtil.registerGroup = registerGroup

function HighlightUtil.registerGroups(items)
	for _, item in items do
		registerGroup(item)
	end
end

HighlightUtil.createHighlight = createHighlight

function HighlightUtil.getGroup(p: string)
	local v2 = v[p]
	local highlights = {}

	if v2 then
		for _, highlight in v2.model:GetChildren() do
			if not highlight:IsA("Highlight") then
				table.insert(highlights, highlight)
			end
		end
	end

	return highlights
end

function HighlightUtil.getGroupModel(p: string)
	local v2 = v[p]

	return if v2 then v2.model else nil
end

function HighlightUtil.highlighted(p): boolean
	for _, v2 in pairs(v) do
		if p.Parent == v2.model then
			return true
		end
	end

	return false
end

function HighlightUtil.highlight(p: string, instance)
	assert(v[p], `HighlightGroup with name "{p}" does not exist.`)

	local v2 = v[p]
	local parent = instance.Parent

	if v2.objects[instance] then
		error(`Object "{instance:GetFullName()}" is already highlighted in group "{p}".`)
	end

	v2.objects[instance] = true
	v2.parents[instance] = parent
	instance.Parent = v2.model

	if not v2.model:IsDescendantOf(workspace) then
		v2.model.Parent = workspace
	end

	return function()
		if instance.Parent ~= v2.model then
			return
		end

		instance.Parent = parent

		if #v2.model:GetChildren() < 2 then
			v2.model.Parent = nil
		end
	end
end

return HighlightUtil