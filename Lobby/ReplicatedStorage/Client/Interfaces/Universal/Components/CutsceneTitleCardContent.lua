local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CutsceneStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.CutsceneStore)
local CutsceneTitleCard = require(script.Parent.CutsceneTitleCard)
local React = require(ReplicatedStorage.Shared.UI.React)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)

local createElement = React.createElement
local useEffect = React.useEffect
local useState = React.useState

local function CutsceneTitleCardContent()
	local v = useCharmSelector(CutsceneStore.getState, function(p)
		return p.titleCard
	end)

	local state, setState = useState(nil)

	useEffect(function()
		if v then
			setState(v)
		end
	end, { v })

	local v2 = v or state

	if v2 then
		return createElement(CutsceneTitleCard, {
			title = v2.title,
			caption = v2.caption,
			visible = v ~= nil
		})
	end

	return nil
end

return CutsceneTitleCardContent