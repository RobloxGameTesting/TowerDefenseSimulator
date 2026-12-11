local v = _G[script]
local signal = v.import(script, v.getModule(script, "@rbxts", "beacon").out).Signal
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local function fn(ticket)
	local status = ticket.status
	local options = ticket.options

	if status == "pending" then
		return { type = "create", ticket = options }
	end

	if status == "matching" or status == "confirming" then
		return { type = "confirm", ticketId = options.id }
	end

	if status == "canceling" then
		return { type = "cancel", ticketId = options.id }
	end
end

local object = setmetatable({}, {
	__tostring = function(): string
		return "Client"
	end
})

object.__index = object
function object.new(...)
	local object2 = setmetatable({}, object)
	return object2:constructor(...) or object2
end

function object:constructor(url)
	self.url = url
	self.tickets = {}
	self.onCreate = signal.new()
	self.onMatch = signal.new()
	self.onCancel = signal.new()
	self.onError = signal.new()
	self.onCreateError = signal.new()
	self.onStatusChange = signal.new()
	self.onTicketMissing = signal.new()
	self:startTickLoop()
end
function object:generateActions()
	local actions = {}

	for _, ticket in self.tickets do
		local v2 = fn(ticket)

		if v2 then
			table.insert(actions, v2)
		end
	end

	return actions
end

object.update = v.async(function(p, p2)
	local async = HttpService:RequestAsync({
		Method = "POST",
		Url = `{p.url}/api/update`,
		Body = HttpService:JSONEncode(p2),
		Headers = { ["Content-Type"] = "application/json" }
	})

	assert(async.Success, `{async.StatusCode} {async.StatusMessage}`)
	return HttpService:JSONDecode(async.Body)
end)

function object:changeStatus(p, status)
	if p.status == status then
		return nil
	end

	p.status = status
	self.onStatusChange:Fire(p)
end
object.tick = v.async(function(object2)
	local actions = object2:generateActions()

	if #actions == 0 then
		return nil
	end

	local v2 = v.await(object2:update(actions))

	for _, v3 in v2 do
		if v3.success or v3.type ~= "create" then
			continue
		end

		local ticket = object2.tickets[v3.action.ticket.id]

		if not ticket then
			continue
		end

		object2.tickets[ticket.options.id] = nil
		object2.onCreateError:Fire(ticket, v3.code)
	end

	for _, v3 in v2 do
		if not v3.success then
			continue
		end

		if v3.type == "create" then
			local ticket = object2.tickets[v3.result.ticketId]

			if ticket and ticket.status ~= "canceling" then
				object2:changeStatus(ticket, "matching")
			end
		elseif v3.type == "confirm" then
			local result = v3.result
			local ticket = object2.tickets[result.ticketId]

			if ticket then
				if result.exists then
					if ticket.status ~= "canceling" then
						object2:changeStatus(ticket, result.status)
					end

					if result.status == "ready" then
						object2.tickets[result.ticketId] = nil
						object2.onMatch:Fire(ticket, result.match)
					end
				else
					object2.tickets[result.ticketId] = nil
					object2.onTicketMissing:Fire(ticket)
				end
			end
		elseif v3.type == "cancel" then
			local result = v3.result
			local ticket = object2.tickets[result.ticketId]

			if ticket then
				object2.tickets[result.ticketId] = nil
				object2.onCancel:Fire(ticket)
			end
		end
	end
end)
function object:startTickLoop()
	self.tickLoopNonce = HttpService:GenerateGUID(false)
	local tickLoopNonce = self.tickLoopNonce
	task.spawn(v.async(function()
		while self.tickLoopNonce == tickLoopNonce do
			self.tickPromise = v.Promise.all({
				v.Promise.delay(1),
				self:tick():catch(function(p)
					return self.onError:Fire(p)
				end)
			})

			v.await(self.tickPromise)
		end
	end))
end
function object:cancelTicket(p): boolean
	local status = p.status

	if status == "confirming" or status == "ready" then
		return false
	end

	self:changeStatus(p, "canceling")
	return true
end

function object:getEntryInvolvingPlayer(p)
	local userId = tostring(p.UserId)

	for _, ticket in self.tickets do
		for _, player in ticket.options.players do
			if player.userId == userId then
				return ticket
			end
		end
	end
end
function object.getPlayersFromEntry(_, p)
	local playerByUserIds = {}

	for _, player in p.options.players do
		local userId = tonumber(player.userId)

		if not (userId ~= 0 and userId == userId and userId) then
			continue
		end

		local playerByUserId = Players:GetPlayerByUserId(userId)

		if playerByUserId then
			table.insert(playerByUserIds, playerByUserId)
		end
	end

	return playerByUserIds
end

function object:cancelTicketInvolving(p)
	local entryInvolvingPlayer = self:getEntryInvolvingPlayer(p)

	if entryInvolvingPlayer then
		return self:cancelTicket(entryInvolvingPlayer)
	end

	return false
end

function object:isBusy(p): boolean
	return self:getEntryInvolvingPlayer(p) ~= nil
end

function object:validateOptions(data)
	local players = data.players

	if #players == 0 then
		error("ticket has no players!")
	end

	if #players > data.desiredPlayerCount then
		error("ticket has too many players!")
	end

	if typeof(data.queue) ~= "string" then
		error("queue is not a string!")
	end
end
function object:createTicket(p)
	local ticket = HttpService:GenerateGUID(false)
	self:validateOptions(p)
	local tickets = self.tickets
	local v2 = { status = "pending" }

	local clone = table.clone(p)
	setmetatable(clone, nil)
	clone.id = ticket
	v2.options = clone
	tickets[ticket] = v2
	return ticket
end

object.testConnection = v.async(function(p)
	local async = HttpService:RequestAsync({ Method = "GET", Url = `{p.url}/api/up` })

	assert(async.Success, `{async.StatusCode} {async.StatusMessage}`)
end)
object.destroy = v.async(function(object2)
	object2.tickLoopNonce = nil

	if object2.tickPromise then
		v.await(object2.tickPromise:catch(warn))
	end

	for _, ticket in object2.tickets do
		object2:cancelTicket(ticket)
	end

	v.await(object2:tick():catch(warn))
end)

return { Client = object }