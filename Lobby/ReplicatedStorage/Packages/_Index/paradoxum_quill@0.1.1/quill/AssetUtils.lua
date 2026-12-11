require(script.Parent.Types)

local AssetUtils = {}

local function isTable(p): boolean -- 15 equivalent calls inferred from this helper
	return typeof(p) == "table"
end

function AssetUtils.isGraphDialog(data)
	return isTable(data) -- inferred equivalent call
		and isTable(data.nodes) -- inferred equivalent call
		and isTable(data.strings) -- inferred equivalent call
		and isTable(data.actions) -- inferred equivalent call
		and isTable(data.predicates) -- inferred equivalent call
end

function AssetUtils.getGraphRootId(p)
	for k, node in p.nodes do
		if isTable(node) and node.t == "root" then -- inferred equivalent call
			return k
		end
	end

	return nil
end

function AssetUtils.hasContent(p)
	if not AssetUtils.isGraphDialog(p) then
		return isTable(p) and isTable(p.dialogBlockChain) and next(p.dialogBlockChain) ~= nil -- inferred equivalent call
	end

	local graphRootId = AssetUtils.getGraphRootId(p)

	if graphRootId ~= nil then
		local node = p.nodes[graphRootId]

		if isTable(node) and node.out and next(node.out) ~= nil then -- inferred equivalent call
			return true
		end
	end

	for _, node in p.nodes do
		if isTable(node) and node.t ~= "root" then -- inferred equivalent call
			return true
		end
	end

	return false
end

function AssetUtils.getNodeTextValues(p, p2)
	local nodeTextValues = {}

	if not isTable(p2) then -- inferred equivalent call
		return nodeTextValues
	end

	local texts = p2.texts

	for _, v in not isTable(texts) and p2.text ~= nil and { p2.text } or texts or {} do -- inferred equivalent call
		table.insert(nodeTextValues, p.strings[v] or "")
	end

	return nodeTextValues
end

function AssetUtils.getGraphNextNodeId(p, p2: number)
	local node = p.nodes[p2]

	if not isTable(node) then -- inferred equivalent call
		return nil
	end

	if node.t == "predicate" then
		return node.yes or node.no or isTable(node.out) and node.out[1] or nil -- inferred equivalent call
	end

	return isTable(node.out) and node.out[1] or nil -- inferred equivalent call
end

return AssetUtils