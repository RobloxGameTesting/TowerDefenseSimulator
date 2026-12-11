local MatchmakingEvent = require(script.Parent.MatchmakingEvent)
local MatchmakingEventSchedule = require(script.Parent.MatchmakingEventSchedule)

local function resolve(all)
	local v = {
		all = all,
		allIds = {},
		headers = {},
		visible = {},
		order = {},
		layoutOrder = {}
	}

	for _, item in all do
		table.insert(v.allIds, item.id)
		v.headers[item.id] = item.header

		if not item.enabled then
			continue
		end

		table.insert(v.visible, item)
		table.insert(v.order, item.id)
		v.layoutOrder[item.id] = #v.order
	end

	return v
end

local v = resolve({
	{
		id = "Event",
		enabled = MatchmakingEventSchedule.isEventEnabled(MatchmakingEvent),
		nav = MatchmakingEvent.nav,
		header = MatchmakingEvent.header
	},
	{
		id = "Survival",
		enabled = true,
		nav = { title = "Survival", icon = 127015963210896 },
		header = { title = "Survival", subtitle = "Choose a classic defense experience." }
	},
	{
		id = "Story",
		enabled = true,
		nav = { title = "Story", icon = 6053790733 },
		header = {
			title = "Story Mode",
			subtitle = "Battle through chapters, missions, and escalating difficulties."
		}
	},
	{
		id = "PVP",
		enabled = true,
		nav = { title = "PVP", icon = 116830879231827 },
		header = { title = "Player vs. Player", subtitle = "Compete against other defenders." }
	},
	{
		id = "Arcade",
		enabled = true,
		nav = { title = "Arcade", icon = 136916938940878 },
		header = {
			title = "Arcade",
			subtitle = "Try fun maps with unique enemies and special rules."
		}
	},
	{
		id = "Sandbox",
		enabled = true,
		nav = { title = "Sandbox", icon = 109699732911399 },
		header = { title = "Sandbox", subtitle = "Experiment with the whole game." }
	}
})

return {
	all = v.all,
	allIds = v.allIds,
	headers = v.headers,
	visible = v.visible,
	order = v.order,
	layoutOrder = v.layoutOrder,
	resolve = resolve
}