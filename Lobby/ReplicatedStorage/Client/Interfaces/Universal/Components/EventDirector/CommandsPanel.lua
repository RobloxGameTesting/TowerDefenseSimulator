local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ActionFields = require(script.Parent.ActionFields)
local CommandTargets = require(script.Parent.CommandTargets)
local Controls = require(script.Parent.Controls)
local LiveMessagePanel = require(script.Parent.LiveMessagePanel)
local React = require(ReplicatedStorage.Shared.UI.React)
local Theme = require(script.Parent.Theme)
require(script.Parent.Types)
local Validation = require(ReplicatedStorage.Shared.Modules.LiveEvents.Validation)

local createElement = React.createElement

local function resultText(result, labelsById) -- 1 equivalent call inferred from this helper
	return `{not result.actionId and "Command" or labelsById[result.actionId] or result.actionId} · {result.status}{not result.message and "" or ` — {result.message}`}`
end

local function CommandsPanel(props)
	local state, setState = React.useState(nil)
	local state2, setState2 = React.useState({})
	local state3, setState3 = React.useState("ThisServer")
	local state4, setState4 = React.useState("")
	local state5, setState5 = React.useState("All")
	local state6, setState6 = React.useState(false)
	local state7, setState7 = React.useState(true)
	local state8, setState8 = React.useState(false)
	local state9, setState9 = React.useState(false)
	local status = props.status
	local capabilities = props.capabilities
	local effects = status.effects or {}
	local results = status.results or {}
	local stop = status.runId ~= nil
		and status.phase ~= "Stopped"
		and status.phase ~= "Ended"
		and status.phase ~= "Idle"
		or #effects > 0
		or status.stopPending == true
	local v

	if status.commandMode == true then
		v = not (status.localOnly == true) and stop
	else
		v = false
	end

	local v2 = capabilities.placeContext == "Game" and "Match"
		or capabilities.placeContext == "Lobby" and "Lobby"
		or "Unknown place"

	local labelsById = {}
	local categorySet = {}
	local categories = {}
	local action2 = nil

	for _, action in props.actions do
		labelsById[action.id] = action.label

		if action.id == state then
			action2 = action
		end

		if categorySet[action.category] then
			continue
		end

		categorySet[action.category] = true
		table.insert(categories, action.category)
	end

	table.sort(categories)
	local options2 = {
		{ id = "All", label = "All commands" }
	}

	for _, v3 in categories do
		table.insert(options2, { id = v3, label = v3 })
	end

	local options = CommandTargets.options(action2, capabilities)
	local flag = false

	for _, option in options do
		if option.id == state3 then
			flag = true
		end
	end

	local v3, text2

	if action2 then
		v3, text2 = Validation.parameters(action2.id, state2)
	else
		v3 = nil
	end

	local unavailableReason = CommandTargets.unavailableReason(state3, capabilities)
	local v4

	if action2 == nil or unavailableReason ~= nil then
		v4 = false
	else
		v4 = not status.stopPending

		if v4 then
			if flag then
				if v3 == nil then
					v4 = false
				else
					v4 = not props.busy
				end
			else
				v4 = flag
			end
		end
	end

	local label = CommandTargets.label(state3, capabilities.placeContext)
	local v5 = capabilities.placeContext == "Lobby" and "lobby activity" or "local activity"

	local modesLabel = CommandTargets.modesLabel(capabilities.broadcastModes)

	local function runCommand()
		if not (v4 and action2 and v3) then
			return
		end

		props.onRunCommand({
			actionId = action2.id,
			version = action2.version,
			target = state3,
			parameters = table.clone(v3)
		})

		if not action2.repeatable then
			setState8(false)
		end
	end

	local v6 = {
		Environment = createElement(Controls.Text, {
			text = `Operating from: {v2} · {status.environment}`,
			color = Theme.muted,
			order = 1
		}),
		BroadcastModes = capabilities.canBroadcast and createElement(Controls.Text, {
			text = `Broadcast gamemodes: {modesLabel}`,
			color = Theme.muted,
			order = 6
		}),
		StopScope = v and createElement(Controls.Text, {
			text = "Stop all stops effects here and sends a best-effort stop to every server.",
			color = Theme.muted,
			order = 7
		}),
		StopPending = status.stopPending and createElement(Controls.Text, {
			text = "Stopped here; the stop was not sent to other servers. Select Retry Stop.",
			color = Theme.warning,
			order = 3
		}),
		Unavailable = not capabilities.canRunCommands and createElement(Controls.Text, {
			text = capabilities.commandUnavailableReason or "Commands are unavailable in this server.",
			color = Theme.warning,
			order = 3
		}),
		Message = status.message and createElement(Controls.Text, {
			text = status.message,
			color = Theme.accent,
			order = 4
		}),
		Error = status.error and createElement(Controls.Text, {
			text = status.error,
			color = Theme.warning,
			order = 5
		})
	}

	local children = {
		EffectsHeading = createElement(Controls.Text, {
			text = capabilities.placeContext == "Lobby" and "Effects in this lobby" or "Effects on this server",
			strong = true,
			order = 100
		}),
		NoEffects = #effects == 0 and createElement(Controls.Text, {
			text = "No active effects on this server.",
			color = Theme.muted,
			order = 101
		}),
		ResultsHeading = createElement(Controls.Text, {
			text = capabilities.placeContext == "Lobby" and "Results in this lobby" or "Results on this server",
			strong = true,
			order = 200
		}),
		ResultsHint = createElement(Controls.Text, {
			text = capabilities.placeContext == "Lobby" and "Game-server commands do not apply in this lobby. A local Skipped result is expected for those commands. Game-server results and effects are not reported here." or "These results describe this server only. Broadcast acceptance does not confirm execution on other servers.",
			color = Theme.muted,
			order = 201
		}),
		NoResults = #results == 0 and createElement(Controls.Text, {
			text = "No commands have reported a result here yet.",
			color = Theme.muted,
			order = 202
		})
	}

	for k, effect in effects do
		children[`Effect_{effect.id}`] = createElement(Controls.Text, {
			text = effect.label,
			color = Theme.accent,
			order = 101 + k
		})
	end

	for i = #results, math.max(1, #results - 4), -1 do
		local result = results[i]
		local formatted = `Result_{i}`
		local text = Controls.Text
		local v7 = { text = resultText(result, labelsById), color = 0, order = 0 } -- inferred equivalent call
		local color

		if string.lower(result.status) == "failed" then
			color = Theme.warning
		else
			color = Theme.text
		end

		v7.color = color
		v7.order = #results + 202 - i
		children[formatted] = createElement(text, v7)
	end

	local element = createElement(Controls.Button, {
		text = `{state9 and "Hide" or "Show"} {v5}`,
		order = 90,
		onActivated = function()
			setState9(not state9)
		end
	})

	local children2 = {
		LiveMessage = createElement(LiveMessagePanel, {
			busy = props.busy,
			canSend = capabilities.canRunCommands == true,
			canBroadcast = capabilities.canBroadcast == true,
			onSend = props.onSendLiveMessage
		}),
		Title = createElement(Controls.Text, {
			text = "Choose a command",
			strong = true,
			size = 20,
			order = 10
		}),
		Search = createElement(Controls.Input, {
			label = "Search commands",
			value = state4,
			onChanged = setState4,
			order = 11
		}),
		Category = createElement(Controls.Select, {
			label = "Category",
			value = state5,
			options = options2,
			onChanged = setState5,
			order = 12
		})
	}
	local count = 0

	for k, action in props.actions do
		if not string.find(string.lower(action.label .. " " .. action.description), string.lower(state4), 1, true) then
			continue
		end

		if not (state5 == "All" or state5 == action.category) then
			continue
		end

		count += 1
		children2[action.id] = createElement(Controls.Button, {
			text = action.label,
			selected = state == action.id,
			disabled = props.busy,
			order = k + 20,
			onActivated = function()
				local defaults = {}

				for _, field in action.fields do
					defaults[field.key] = field.default
				end

				setState(action.id)
				setState2(defaults)

				local choose = CommandTargets.choose
				local v7 = action
				local v8

				if state then
					v8 = state3
				end

				setState3(choose(v7, capabilities, v8))

				setState8(false)
				setState7(false)
			end
		})
	end

	if count == 0 then
		children2.Empty = createElement(Controls.Text, {
			text = "No commands found. Try another search or category.",
			color = Theme.muted,
			order = 20
		})
	end

	if state6 and state7 then
		children2.Feedback = createElement(React.Fragment, {}, v6)
		children2.ActivityToggle = element
		children2.Activity = state9 and createElement(React.Fragment, {}, children)
	end

	local children3 = {
		ActivityToggle = element,
		Feedback = createElement(React.Fragment, {}, v6),
		Activity = state9 and createElement(React.Fragment, {}, children),
		Back = state6 and createElement(Controls.Button, {
			text = "Back to commands",
			order = 0,
			onActivated = function()
				setState7(true)
				setState8(false)
			end
		})
	}

	if action2 then
		children3.Title = createElement(Controls.Text, {
			text = action2.label,
			size = 24,
			strong = true,
			order = 10
		})

		children3.Description = createElement(Controls.Text, {
			text = action2.description,
			color = Theme.muted,
			order = 11
		})

		children3.RepeatHint = action2.repeatable
			and createElement(Controls.Text, {
				text = "Repeatable: run this command again as soon as the previous request finishes. Active spawn batches must finish first.",
				color = Theme.accent,
				order = 15
			})

		children3.Target = createElement(Controls.Select, {
			label = "Run on",
			value = not flag and (#options > 0 and "Choose a target" or "Unavailable here") or state3,
			options = options,
			disabled = props.busy,
			order = 12,
			onChanged = function(p)
				setState3(p)
				setState8(false)
			end
		})

		local text = Controls.Text
		local text3

		if flag then
			if unavailableReason then
				text3 = unavailableReason
			elseif state3 == "EventMatches" then
				text3 = `Runs in matching Game servers in this experience.{capabilities.placeContext == "Lobby" and " You stay in this lobby." or ""} Gamemodes: {modesLabel}. PVP is excluded.`
			else
				text3 = state3 == "EventLobbies"
					and "LIVE broadcast to all lobbies with live events enabled in this experience."
					or `Only players in this {capabilities.placeContext == "Lobby" and "lobby" or "server"} receive this command.`
			end
		else
			text3 = #options > 0
				and "This target is unavailable for this command. Choose one of the available targets."
				or "This command has no supported destination."
		end

		local color

		if flag and state3 == "ThisServer" then
			color = Theme.muted
		else
			color = Theme.warning
		end

		children3.TargetHint = createElement(text, { text = text3, color = color, order = 13 })
		local consequence

		if action2.destructive or action2.confirmation ~= nil then
			consequence = createElement(Controls.Text, {
				text = action2.confirmation or "Permanent changes. Stop cannot restore removed towers or enemies.",
				color = Theme.warning,
				order = 14
			})
		else
			consequence = false
		end

		children3.Consequence = consequence

		children3.Settings = #action2.fields > 0
			and createElement(Controls.Text, { text = "Settings", strong = true, order = 20 })

		children3.Fields = createElement(ActionFields, {
			action = action2,
			parameters = state2,
			disabled = props.busy,
			orderOffset = 20,
			onChange = function(p)
				setState2(p)
				setState8(false)
			end
		})

		children3.ParameterError = text2
			and createElement(Controls.Text, { text = text2, color = Theme.warning, order = 40 })

		if state8 then
			local v7 = { `{state3 == "ThisServer" and "Target" or "LIVE broadcast"}: {label}` }

			if state3 == "EventMatches" then
				table.insert(v7, `Gamemodes: {modesLabel}`)
			end

			for _, field in action2.fields do
				local v8

				if v3 then
					v8 = v3[field.key]
				else
					v8 = state2[field.key]
				end

				table.insert(v7, `{field.label}: {type(v8) == "boolean" and (v8 and "On" or "Off") or tostring(v8)}`)
			end

			if action2.confirmation then
				table.insert(v7, action2.confirmation)
			elseif action2.destructive then
				table.insert(v7, "Removed towers and enemies cannot be restored by Stop.")
			end

			if action2.repeatable then
				table.insert(v7, "Each press runs this command again. Cancel to change its settings.")
			end

			children3 = {
				Feedback = createElement(React.Fragment, {}, v6),
				Title = createElement(Controls.Text, {
					text = `Run {action2.label} now?`,
					size = 24,
					strong = true,
					order = 10
				}),
				Review = createElement(Controls.Text, {
					text = table.concat(v7, "\n"),
					color = Theme.warning,
					order = 11
				})
			}
		end
	else
		children3.Empty = createElement(Controls.Text, {
			text = capabilities.placeContext == "Lobby" and "Run game commands from this lobby. Choose a command, review its settings and game-server target, then select Run now." or "Choose a command to see its target and settings, then select Run now.",
			size = 20,
			order = 10
		})
	end

	local v7

	if action2 == nil then
		v7 = false
	else
		v7 = not (state6 and state7)
	end

	local v8 = state8 and 132 or 114
	local v9 = state8 and 64 or 46
	local v10 = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = function(p)
			setState6(p.AbsoluteSize.X < 900)
		end
	}
	local list

	if state6 and not state7 then
		list = state7
	else
		local scroll = Controls.Scroll
		local size

		if state6 then
			size = UDim2.new(1, 0, 1, -v8 - 10)
		else
			size = UDim2.new(0.36, -6, 1, -v8 - 10)
		end

		list = createElement(scroll, { size = size }, children2)
	end

	local detail = not (state6 and state7)

	if detail then
		local scroll = Controls.Scroll
		local v11 = {
			key = `{state or "empty"}:{state8}`,
			position = 0,
			size = 0
		}
		local position

		if state6 then
			position = UDim2.new()
		else
			position = UDim2.new(0.36, 6, 0, 0)
		end

		v11.position = position
		local size

		if state6 then
			size = UDim2.new(1, 0, 1, -v8 - 10)
		else
			size = UDim2.new(0.64, -6, 1, -v8 - 10)
		end

		v11.size = size
		detail = createElement(scroll, v11, children3)
	end

	local v11 = {
		BackgroundColor3 = Theme.surface,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, -v8),
		Size = UDim2.new(1, 0, 0, v8)
	}
	local v12 = {
		Padding = createElement("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 14)
		}),
		Target = 0,
		Cancel = 0,
		Run = 0,
		Stop = 0
	}

	local v13 = {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, state8 and -102 or 0, 0, v9)
	}

	local text = Controls.Text
	local v14 = {
		text = not v7 and "Choose a command to run now." or `Run on: {label}{flag and not unavailableReason and "" or " (unavailable)"}`,
		color = 0,
		strong = true
	}
	local color

	if v7 and (not flag or state3 ~= "ThisServer") then
		color = Theme.warning
	else
		color = Theme.text
	end

	v14.color = color
	v12.Target = createElement("Frame", v13, { Text = createElement(text, v14) })

	v12.Cancel = state8
		and createElement(
			"Frame",
			{
				AnchorPoint = Vector2.new(1, 0),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.fromOffset(92, 48)
			},
			{
				Button = createElement(Controls.Button, {
					text = "Cancel",
					onActivated = function()
						setState8(false)
					end
				})
			}
		)
	local run

	if v7 then
		local v15 = { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, v9), Size = 0 }
		local size

		if stop then
			size = UDim2.new(0.5, -5, 0, 48)
		else
			size = UDim2.new(1, 0, 0, 48)
		end

		v15.Size = size
		run = createElement("Frame", v15, {
			Button = createElement(Controls.Button, {
				text = props.busy and "Waiting..." or state8 and "Confirm run" or "Run now",
				primary = not state8,
				danger = state8,
				disabled = not v4,
				onActivated = function()
					if not (v4 and action2) then
						return
					end

					if state8 or state3 == "ThisServer" and not action2.destructive and action2.confirmation == nil then
						runCommand()
					else
						setState8(true)
					end
				end
			})
		})
	else
		run = v7
	end

	v12.Run = run

	if stop then
		local position

		if v7 then
			position = UDim2.new(0.5, 5, 0, v9)
		else
			position = UDim2.fromOffset(0, v9)
		end

		local size

		if v7 then
			size = UDim2.new(0.5, -5, 0, 48)
		else
			size = UDim2.new(1, 0, 0, 48)
		end

		stop = createElement("Frame", {
			BackgroundTransparency = 1,
			Position = position,
			Size = size
		}, {
			Button = createElement(Controls.Button, {
				text = status.stopPending and "Retry Stop" or v and "Stop all" or "Stop effects",
				danger = true,
				onActivated = props.onStop
			})
		})
	end

	v12.Stop = stop
	return createElement("Frame", v10, {
		List = list,
		Detail = detail,
		Footer = createElement("Frame", v11, v12)
	})
end

return CommandsPanel