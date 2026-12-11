require(script.Parent.Types)

local CommandTargets = {}

function CommandTargets.label(p: string, p2: string?): string
	if p == "EventMatches" then
		return "All configured game servers"
	elseif p == "EventLobbies" then
		return "All lobbies"
	end

	if p2 == "Lobby" then
		return "This lobby only"
	elseif p2 == "Game" then
		return "This game server only"
	end

	return "This server only"
end

function CommandTargets.modesLabel(list)
	if not list then
		return "Loading gamemodes"
	end

	if #list == 0 then
		return "No gamemodes enabled"
	end

	return (table.concat(list, ", "))
end

function CommandTargets.options(p, p2)
	local v = {}

	if not p then
		return v
	end

	if table.find(p.contexts, "Game") then
		table.insert(v, {
			id = "EventMatches",
			label = CommandTargets.label("EventMatches")
		})
	end

	if table.find(p.contexts, "Lobby") then
		table.insert(v, {
			id = "EventLobbies",
			label = CommandTargets.label("EventLobbies")
		})
	end

	if p2.placeContext and table.find(p.contexts, p2.placeContext) then
		table.insert(v, {
			id = "ThisServer",
			label = CommandTargets.label("ThisServer", p2.placeContext)
		})
	end

	return v
end

function CommandTargets.choose(p, p2, p3: string?)
	local options = CommandTargets.options(p, p2)

	for _, option in options do
		if option.id == p.defaultTarget then
			return option.id
		end
	end

	for _, option in options do
		if option.id == p3 then
			return option.id
		end
	end

	if p2.placeContext == "Lobby" and table.find(p.contexts, "Game") then
		return "EventMatches"
	end

	for _, option in options do
		if option.id == "ThisServer" then
			return option.id
		end
	end

	return if options[1] then options[1].id else "ThisServer"
end

function CommandTargets.unavailableReason(p: string, data)
	if data.canRunCommands ~= true then
		return data.commandUnavailableReason or "Waiting for command access from this server."
	end

	if p ~= "ThisServer" and data.canBroadcast ~= true then
		return data.broadcastUnavailableReason or "Cross-server commands are unavailable in this server."
	end

	if p ~= "EventMatches" then
		return nil
	end

	if not data.broadcastModes then
		return "Loading the configured gamemodes."
	end

	if #data.broadcastModes == 0 then
		return "No gamemodes are enabled. Set live-event-modes to the modes that should receive commands."
	end

	return nil
end

return CommandTargets