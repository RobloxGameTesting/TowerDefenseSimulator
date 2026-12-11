local Definitions = require(script.Parent.Definitions)
local Validation = require(script.Parent.Validation)

local Commands = {}
Commands.MessageVersion = 2
Commands.MessageLimit = 900
Commands.SessionSeed = 1
local v = {
	operation = true,
	requestId = true,
	actionId = true,
	version = true,
	target = true,
	parameters = true,
	runId = true,
	controlRevision = true
}

local v2 = {
	v = true,
	k = true,
	r = true,
	a = true,
	n = true,
	t = true,
	p = true,
	i = true,
	d = true,
	o = true,
	c = true
}

local v3 = {
	v = true,
	k = true,
	r = true,
	i = true,
	o = true,
	c = true
}

local function buildCue(p: string, id: string, version: number, target: string, parameters) -- 2 equivalent calls inferred from this helper
	return {
		id = "command-" .. p,
		section = "",
		actionId = id,
		version = version,
		enabled = true,
		trigger = "Manual",
		at = 0,
		target = target,
		parameters = parameters
	}
end

function Commands.normalize(p, p2: string)
	if type(p) ~= "table" then
		return nil, "Invalid command request."
	end

	for k in p do
		if not v[k] then
			return nil, "Command request contains an unsupported field."
		end
	end

	if
		p.operation ~= "run-command"
		or type(p.requestId) ~= "string"
		or #p.requestId ~= 36
		or not string.match(p.requestId, "^[%w_%-]+$")
	then
		return nil, "Invalid command request."
	end

	if p2 ~= "Lobby" and p2 ~= "Game" then
		return nil, "This place cannot run event commands."
	end

	if p.runId == nil then
		if p.controlRevision ~= nil and p.controlRevision ~= 0 then
			return nil, "The command session version is invalid."
		end
	elseif
		type(p.runId) ~= "string"
		or #p.runId > 64
		or not string.match(p.runId, "^[%w_%-]+$")
		or not Validation.finite(p.controlRevision)
		or p.controlRevision < 0
		or p.controlRevision % 1 ~= 0
	then
		return nil, "The command session version is invalid."
	end

	local v4

	if type(p.actionId) == "string" then
		v4 = Definitions.ById[p.actionId]
	end

	if not v4 or p.version ~= v4.version then
		return nil, "This command version is unavailable. Reload the command catalog."
	end

	if p.target ~= "ThisServer" then
		if p.target == "EventLobbies" then
			p2 = "Lobby"
		elseif p.target == "EventMatches" then
			p2 = "Game"
		else
			return nil, "Choose a supported command target."
		end
	end

	if not table.find(v4.contexts, p2) then
		return nil, "This command is unavailable in the selected place."
	end

	local parameters, v5 = Validation.parameters(p.actionId, p.parameters)

	if not parameters then
		return nil, v5
	end

	return buildCue(p.requestId, v4.id, v4.version, p.target, parameters), nil -- inferred equivalent call
end

function Commands.eligible(p, p2, data, p3: number?): (boolean, nil | string)
	if
		type(p2) ~= "table"
		or type(p2.originServer) ~= "string"
		or p2.originContext ~= "Game" and p2.originContext ~= "Lobby"
	then
		return false, "Command delivery metadata is unavailable."
	end

	local v4 = Definitions.ById[p.actionId]

	if not (v4 and table.find(v4.contexts, data.context)) then
		return false, "This command belongs in the other place."
	end

	local v5

	if p.target == "ThisServer" then
		v5 = p2.originContext
	else
		v5 = p.target == "EventLobbies" and "Lobby" or p.target == "EventMatches" and "Game" or nil
	end

	if v5 ~= data.context then
		return false, "This command targets the other place."
	end

	if p.target == "ThisServer" and p2.originServer ~= data.serverId then
		return false, "This command targets the issuing server."
	end

	if Validation.finite(p3) and Validation.finite(data.eligibleSince) and not (p3 < data.eligibleSince) then
		return true, nil
	end

	return false, "This server or match joined after the command was issued."
end

local function oversizeProblem(count: number)
	return string.format(
		"This command is too large to broadcast (%d bytes; limit %d). Shorten its text or enemy pools.",
		count,
		Commands.MessageLimit
	)
end

function Commands.encode(data, callback)
	local cue = data.cue

	if cue.target == "ThisServer" then
		return nil, "This command cannot be broadcast to This Server."
	end

	local v4 = string.match(data.id, "/manual/([%w_%-]+)$")

	if not v4 or #v4 ~= 36 then
		return nil, "This command has no broadcastable request id."
	end

	local delivery = data.delivery
	local v5 = {
		v = Commands.MessageVersion,
		k = "c",
		r = v4,
		a = cue.actionId,
		n = cue.version,
		t = cue.target,
		p = cue.parameters,
		i = data.issuedAt,
		d = data.deadline,
		o = delivery.originServer,
		c = delivery.originContext
	}

	local count = #callback(v5)

	if count <= Commands.MessageLimit then
		return v5, count
	end

	return nil, oversizeProblem(count)
end

function Commands.encodeStop(p: string, p2: number, p3: string, p4: string, callback)
	local v4 = {
		v = Commands.MessageVersion,
		k = "s",
		r = p,
		i = p2,
		o = p3,
		c = p4
	}

	local count = #callback(v4)

	if count <= Commands.MessageLimit then
		return v4, count
	end

	return nil, oversizeProblem(count)
end

function Commands.decode(p, p2: number)
	if type(p) ~= "table" then
		return nil, "Invalid command message."
	end

	if p.v ~= Commands.MessageVersion then
		return nil, "Unsupported command message version."
	end

	if p.k ~= "c" and p.k ~= "s" then
		return nil, "Unsupported command message kind."
	end

	local v4 = if p.k == "c" then v2 else v3

	for k in p do
		if not v4[k] then
			return nil, "Command message contains an unsupported field."
		end
	end

	if type(p.r) ~= "string" or #p.r ~= 36 or not string.match(p.r, "^[%w_%-]+$") then
		return nil, "Invalid command message identifier."
	end

	if not Validation.finite(p.i) then
		return nil, "Invalid command message timing."
	end

	if type(p.o) ~= "string" or #p.o > 64 then
		return nil, "Invalid command message origin."
	end

	if p.c ~= "Lobby" and p.c ~= "Game" then
		return nil, "Invalid command message origin context."
	end

	local delivery = { originServer = p.o, originContext = p.c }

	if p.k == "s" then
		return { kind = "stop", requestId = p.r, issuedAt = p.i, delivery = delivery }, nil
	end

	local v5

	if type(p.a) == "string" then
		v5 = Definitions.ById[p.a]
	end

	if not v5 or p.n ~= v5.version then
		return nil, "This command version is unavailable. Reload the command catalog."
	end

	if p.t ~= "EventLobbies" and p.t ~= "EventMatches" then
		return nil, "Choose a supported command target."
	end

	local v6 = p.t == "EventLobbies" and "Lobby" or "Game"

	if not table.find(v5.contexts, v6) then
		return nil, "This command is unavailable in the selected place."
	end

	local parameters, v7 = Validation.parameters(p.a, p.p)

	if not parameters then
		return nil, v7
	end

	if not Validation.finite(p.d) or p.d < p.i or p.d > p.i + Definitions.ManualDeliveryWindow then
		return nil, "Invalid command message deadline."
	end

	if p.d < p2 then
		return nil, "expired"
	end

	local cue = buildCue(p.r, v5.id, v5.version, p.t, parameters) -- inferred equivalent call
	return {
		kind = "command",
		requestId = p.r,
		cue = cue,
		issuedAt = p.i,
		deadline = p.d,
		delivery = delivery
	}, nil
end

function Commands.accept(p, p2: number, p3: string, flag: boolean)
	if not flag then
		return nil, nil
	end

	local decoded, v4 = Commands.decode(p, p2)

	if decoded then
		if decoded.delivery.originServer == p3 then
			return nil, nil
		end

		return decoded, nil
	else
		local v5 = nil

		if v4 == "expired" then
			return v5, nil
		end

		return v5, v4
	end
end

function Commands.resendable(data, p: string, p2: number)
	if type(data) ~= "table" or data.status ~= "active" or data.expiresAt <= p2 then
		return nil, "This command session is no longer active, so the command was not sent again."
	end

	for _, action in data.actions do
		if action.id == p and p2 <= action.deadline then
			return action, nil
		end
	end

	return nil, "This command's delivery window has passed, so it was not sent again."
end

return Commands