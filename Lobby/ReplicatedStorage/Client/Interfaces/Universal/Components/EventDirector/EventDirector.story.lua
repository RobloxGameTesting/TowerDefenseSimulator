local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Definitions = require(ReplicatedStorage.Shared.Modules.LiveEvents.Definitions)
local parentModule = require(script.Parent)
local React = require(ReplicatedStorage.Shared.UI.React)
local ReactRoblox = require(ReplicatedStorage.Shared.UI.ReactRoblox)
require(script.Parent.Types)

local createElement = React.createElement

local function DirectorStory(p)
	local host = p.host
	local ref = React.useRef(0)
	local state, setState = React.useState({
		phase = "Idle",
		environment = "UI Labs fixture",
		results = {}
	})

	local broadcastModes = host.controls.noBroadcastModes and {}
		or host.controls.normalPveModes and { "Hardcore", "Survival" }
		or { "Event" }
	local clone = table.clone(state)
	clone.broadcastModes = broadcastModes
	clone.localOnly = host.controls.studio
	clone.environment = host.controls.studio and "UI Labs Studio fixture" or "UI Labs published test fixture"

	if host.controls.failed then
		clone.error = "Fixture: the server rejected the request. No command was applied."
	end

	if host.controls.stopPending then
		clone.phase = "Stopped"
		clone.commandMode = true
		clone.stopPending = true
		clone.runId = "fixture_pending_stop"
		clone.effects = {}
	end

	local v = {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(7, 10, 16),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = 0
	}
	local size

	if host.controls.smallScreen then
		size = UDim2.fromOffset(390, 700)
	else
		size = UDim2.fromScale(1, 1)
	end

	v.Size = size
	return createElement("Frame", v, {
		FixtureLabel = createElement("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 24),
			Text = "UI LABS FIXTURE · no game actions",
			TextColor3 = Color3.fromRGB(195, 208, 226),
			TextSize = 13
		}),
		Panel = createElement(
			"Frame",
			{
				BackgroundTransparency = 1,
				Position = UDim2.fromOffset(0, 24),
				Size = UDim2.new(1, 0, 1, -24)
			},
			{
				Director = createElement(parentModule, {
					actions = Definitions.Actions,
					status = clone,
					busy = host.controls.pending,
					capabilities = {
						canRunCommands = not host.controls.unavailable or host.controls.studio,
						canBroadcast = not (host.controls.studio or host.controls.unavailable),
						broadcastModes = broadcastModes,
						broadcastUnavailableReason = host.controls.studio and "Fixture: Studio cannot send cross-server commands. Open the lobby in the Roblox app." or host.controls.unavailable and "Fixture: live events are disabled in this experience's config." or nil,
						placeContext = host.controls.lobby and "Lobby" or "Game",
						commandUnavailableReason = host.controls.unavailable and "Fixture: live events are disabled in deployment configuration." or nil
					},
					onRunCommand = function(data)
						if host.controls.failed then
							return
						end

						ref.current += 1
						local formatted = `fixture_command_{ref.current}`
						local v2

						if data.target == "ThisServer" then
							v2 = true
						else
							v2 = data.target == "EventLobbies" and host.controls.lobby

							if not v2 then
								if data.target == "EventMatches" then
									v2 = not host.controls.lobby
								else
									v2 = false
								end
							end
						end

						local clone2 = table.clone(state)
						clone2.commandMode = true
						clone2.phase = "Running"
						clone2.runId = "fixture_commands"
						clone2.name = "Live commands"
						clone2.currentCueId = formatted
						clone2.message = data.target == "ThisServer" and "Fixture: accepted on this server."
							or `Fixture: {Definitions.ById[data.actionId].label} sent to {data.target ~= "EventMatches" and "all Event lobbies" or `all configured game servers ({table.concat(broadcastModes, ", ")})`}. Remote execution is not confirmed.`
						clone2.results = table.clone(state.results or {})
						table.insert(clone2.results, {
							id = formatted,
							cueId = formatted,
							actionId = data.actionId,
							status = v2 and "Applied" or "Skipped",
							message = v2 and "UI Labs fixture only; no gameplay was changed." or "This command targets the other place."
						})

						clone2.effects = table.clone(state.effects or {})

						if v2 and type(data.parameters.duration) == "number" then
							table.insert(clone2.effects, {
								id = formatted,
								label = Definitions.ById[data.actionId].label
							})
						end

						setState(clone2)
					end,
					onAction = function(p2)
						local clone2 = table.clone(state)

						if p2 == "send-live-message" then
							clone2.message = "Preview only: no live message was broadcast."
							setState(clone2)
						elseif p2 == "stop" then
							clone2.phase = "Stopped"
							clone2.runId = nil
							clone2.currentCueId = nil
							clone2.effects = {}
							setState(clone2)
						end
					end
				})
			}
		)
	})
end

local function Story(host)
	return createElement(DirectorStory, { key = `{host.controls.lobby}`, host = host })
end

return {
	react = React,
	reactRoblox = ReactRoblox,
	controls = {
		failed = false,
		pending = false,
		smallScreen = false,
		studio = false,
		lobby = true,
		unavailable = false,
		stopPending = false,
		normalPveModes = false,
		noBroadcastModes = false
	},
	story = Story
}