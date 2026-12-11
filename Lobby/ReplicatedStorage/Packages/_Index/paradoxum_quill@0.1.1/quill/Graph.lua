require(script.Parent.Types)

local Graph = {}

local v = {
	root = 1,
	prompt = 2,
	response = 3,
	command = 4,
	predicate = 5
}

local function shallowCloneArray(out) -- 2 equivalent calls inferred from this helper
	local result = {}

	if not out then
		return result
	end

	for k, item in out do
		result[k] = item
	end

	return result
end

local function deepClone(items)
	if typeof(items) ~= "table" then
		return items
	end

	local result = {}

	for k, item in items do
		result[k] = deepClone(item)
	end

	return result
end

local function serializeString(value: string)
	return `"{value:gsub("\\", "\\\\"):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t"):gsub("\"", "\\\"")}"`
end

local function appendLine(list, count: number, p: string) -- 12 equivalent calls inferred from this helper
	table.insert(list, string.rep("\t", count) .. p)
end

local function getSortedNodeIds(items)
	local sortedNodeIds = {}

	for k in items do
		table.insert(sortedNodeIds, k)
	end

	table.sort(sortedNodeIds)
	return sortedNodeIds
end

local function getOutgoingNodes(node) -- 2 equivalent calls inferred from this helper
	local outgoingNodes = shallowCloneArray(node.out) -- inferred equivalent call

	if node.t ~= "predicate" then
		return outgoingNodes
	end

	if node.yes then
		table.insert(outgoingNodes, node.yes)
	end

	if node.no then
		table.insert(outgoingNodes, node.no)
	end

	return outgoingNodes
end

function Graph.new()
	return {
		name = nil,
		strings = {},
		actions = {},
		predicates = {},
		nodes = {
			{ t = "root", x = 0, y = 0, out = {} }
		}
	}
end

function Graph.clone(p)
	return (deepClone(p))
end

function Graph.getRootId(p)
	for k, node in p.nodes do
		if node.t == "root" then
			return k
		end
	end

	return nil
end

function Graph.getNextNodeId(p)
	local nextNodeId = 1

	for k in p.nodes do
		if nextNodeId <= k then
			nextNodeId = k + 1
		end
	end

	return nextNodeId
end

function Graph.getNodeLabel(data, p: number)
	local node = data.nodes[p]

	if not node then
		return `Missing #{p}`
	end

	if node.t == "prompt" or node.t == "response" then
		local selected = node.texts and data.strings[node.texts[1]]

		if selected and selected ~= "" then
			return selected
		end
	elseif node.t == "command" then
		local selected = node.action and data.actions[node.action]

		if selected and selected ~= "" then
			return selected
		end
	elseif node.t == "predicate" then
		local selected = node.predicate and data.predicates[node.predicate]

		if selected and selected ~= "" then
			return selected
		end
	end

	return string.upper(node.t:sub(1, 1)) .. node.t:sub(2)
end

function Graph.getNodeTexts(p, p2)
	local strings = {}

	if not p2.texts then
		return strings
	end

	for _, text in p2.texts do
		local str = p.strings[text]

		if str then
			table.insert(strings, str)
		end
	end

	return strings
end

function Graph.getOutgoing(p, p2)
	local nodes = {}

	if not p2.out then
		return nodes
	end

	for _, v2 in p2.out do
		local node = p.nodes[v2]

		if node then
			table.insert(nodes, node)
		end
	end

	return nodes
end

function Graph.validate(data)
	local errors = {}
	local warnings = {}
	local v2 = {}

	for k, node in data.nodes do
		if node.t == "root" then
			table.insert(v2, k)
		end

		if node.t == "prompt" or node.t == "response" then
			if node.texts then
				for _, text in node.texts do
					if not data.strings[text] then
						table.insert(errors, {
							code = "missing_text",
							message = `Node {k} references missing text index {text}.`,
							nodeId = k
						})
					end
				end
			end
		elseif node.t == "command" then
			if node.action and not data.actions[node.action] then
				table.insert(errors, {
					code = "missing_action",
					message = `Node {k} references missing action index {node.action}.`,
					nodeId = k
				})
			end
		elseif node.t == "predicate" then
			if node.predicate and not data.predicates[node.predicate] then
				table.insert(errors, {
					code = "missing_predicate",
					message = `Node {k} references missing predicate index {node.predicate}.`,
					nodeId = k
				})
			end
		elseif v[node.t] == nil then
			table.insert(errors, {
				code = "unknown_node_type",
				message = `Node {k} has unsupported type {tostring(node.t)}.`,
				nodeId = k
			})
		end

		local outgoingNodes = getOutgoingNodes(node) -- inferred equivalent call

		for _, outgoingNode in outgoingNodes do
			if data.nodes[outgoingNode] == nil then
				table.insert(errors, {
					code = "missing_target",
					message = `Node {k} points to missing node {outgoingNode}.`,
					nodeId = k
				})
			end
		end

		if node.t == "root" and node.out and #node.out == 0 then
			table.insert(warnings, {
				code = "empty_root",
				message = `Root node {k} has no outgoing edge.`,
				nodeId = k
			})
		end
	end

	table.sort(v2)

	if #v2 == 0 then
		table.insert(errors, {
			code = "missing_root",
			message = "Graph must include exactly one root node."
		})
	elseif #v2 > 1 then
		table.insert(errors, {
			code = "multiple_roots",
			message = "Graph contains multiple root nodes."
		})
	end

	local rootId = v2[1]

	if rootId then
		local set = {}

		set[rootId] = true
		local outgoingNodes = { rootId }
		local v3 = 1

		while v3 <= #outgoingNodes do
			local v4 = outgoingNodes[v3]
			v3 += 1

			local node = data.nodes[v4]

			if not node then
				continue
			end

			local outgoingNodes2 = getOutgoingNodes(node) -- inferred equivalent call

			for _, outgoingNode in outgoingNodes2 do
				if not data.nodes[outgoingNode] or set[outgoingNode] then
					continue
				end

				set[outgoingNode] = true
				table.insert(outgoingNodes, outgoingNode)
			end
		end

		for k in data.nodes do
			if not set[k] then
				table.insert(warnings, {
					code = "unreachable_node",
					message = `Node {k} is unreachable from the root.`,
					nodeId = k
				})
			end
		end
	end

	table.sort(errors, function(a, b): boolean
		return (a.nodeId or 0) < (b.nodeId or 0)
	end)

	table.sort(warnings, function(a, b): boolean
		return (a.nodeId or 0) < (b.nodeId or 0)
	end)

	return { errors = errors, warnings = warnings, rootId = rootId }
end

function Graph.compile(p)
	local clone = Graph.clone(p)
	table.freeze(clone.strings)
	table.freeze(clone.actions)
	table.freeze(clone.predicates)

	for _, list in clone.nodes do
		table.freeze(list)
	end

	table.freeze(clone.nodes)
	table.freeze(clone)
	return clone
end

function Graph.toModuleSource(data)
	local v2 = { "return {" }
	appendLine(v2, 1, "strings = {") -- inferred equivalent call

	for _, str in data.strings do
		appendLine(v2, 2, serializeString(str) .. ",") -- inferred equivalent call
	end

	appendLine(v2, 1, "},") -- inferred equivalent call
	appendLine(v2, 1, "actions = {") -- inferred equivalent call

	for _, action in data.actions do
		appendLine(v2, 2, serializeString(action) .. ",") -- inferred equivalent call
	end

	appendLine(v2, 1, "},") -- inferred equivalent call
	appendLine(v2, 1, "predicates = {") -- inferred equivalent call

	for _, predicate in data.predicates do
		appendLine(v2, 2, serializeString(predicate) .. ",") -- inferred equivalent call
	end

	appendLine(v2, 1, "},") -- inferred equivalent call
	appendLine(v2, 1, "nodes = {") -- inferred equivalent call
	local v3 = {}

	for k in data.nodes do
		table.insert(v3, k)
	end

	table.sort(v3)

	for _, v4 in v3 do
		local node = data.nodes[v4]
		local v5 = { `t = {serializeString(node.t)}` }

		if node.t == "prompt" or node.t == "response" then
			if node.texts then
				local v6 = {}

				for _, text in node.texts do
					table.insert(v6, (tostring(text)))
				end

				table.insert(v5, "texts = { " .. table.concat(v6, ", ") .. " }")
			end
		elseif node.t == "command" then
			if node.action then
				table.insert(v5, `action = {node.action}`)
			end
		elseif node.t == "predicate" then
			if node.predicate then
				table.insert(v5, `predicate = {node.predicate}`)
			end

			if node.yes then
				table.insert(v5, `yes = {node.yes}`)
			end

			if node.no then
				table.insert(v5, `no = {node.no}`)
			end
		end

		if node.t == "prompt" and node.skip ~= nil then
			table.insert(v5, `skip = {tostring(node.skip)}`)
		end

		if node.x ~= nil then
			table.insert(v5, `x = {node.x}`)
		end

		if node.y ~= nil then
			table.insert(v5, `y = {node.y}`)
		end

		local result = shallowCloneArray(node.out) -- inferred equivalent call
		local v6 = {}

		for _, v7 in result do
			table.insert(v6, (tostring(v7)))
		end

		table.insert(v5, "out = { " .. table.concat(v6, ", ") .. " }")

		appendLine(v2, 2, "[" .. tostring(v4) .. "] = { " .. table.concat(v5, ", ") .. " },") -- inferred equivalent call
	end

	appendLine(v2, 1, "},") -- inferred equivalent call
	table.insert(v2, "}")
	return table.concat(v2, "\n")
end

return Graph