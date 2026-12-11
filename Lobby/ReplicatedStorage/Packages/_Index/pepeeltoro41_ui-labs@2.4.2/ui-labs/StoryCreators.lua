local StoryCreators = {}
require(script.Parent.Types)

local function CombineTableInfo(p, items) -- 6 equivalent calls inferred from this helper
	for k, item in pairs(items) do
		p[k] = item
	end

	return p
end

function StoryCreators.CreateRoactStory(items, story)
	return CombineTableInfo({ use = "roact", story = story }, items) -- inferred equivalent call
end

function StoryCreators.CreateReactStory(items, story)
	return CombineTableInfo({ use = "react", story = story }, items) -- inferred equivalent call
end

function StoryCreators.CreateFusionStory(items, story)
	return CombineTableInfo({ use = "fusion", story = story }, items) -- inferred equivalent call
end

function StoryCreators.CreateIrisStory(items, story)
	return CombineTableInfo({ use = "iris", story = story }, items) -- inferred equivalent call
end

function StoryCreators.CreateVideStory(items, story)
	return CombineTableInfo({ use = "Vide", story = story }, items) -- inferred equivalent call
end

function StoryCreators.CreateGenericStory(items, render)
	return CombineTableInfo({ render = render }, items) -- inferred equivalent call
end

return StoryCreators