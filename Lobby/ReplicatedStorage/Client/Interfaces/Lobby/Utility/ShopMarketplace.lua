local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ShopCostUtils = require(ReplicatedStorage.Shared.Modules.ShopCostUtils)

local ShopMarketplace = {}

local function getProps(p) -- 5 equivalent calls inferred from this helper
	if type(p) == "table" and type(p.props) == "table" then
		return p.props
	end

	return {}
end

local function addProduct(p, kind: string, id)
	if id ~= nil then
		p[`{kind}:{id}`] = { kind = kind, id = id }
	end
end

local function visitGamepassChildren(options, fn)
	for _, v in options or {} do
		for _, v2 in v.components or {} do
			if not ShopMarketplace.isGamepassSection(v2) then
				continue
			end

			for _, v3 in v2.children or {} do
				local gamepassId = ShopMarketplace.resolveGamepassId(getProps(v3), nil) -- inferred equivalent call

				if gamepassId then
					fn(v3, gamepassId)
				end
			end
		end
	end
end

function ShopMarketplace.resolveSubscriptionId(p)
	if type(p) ~= "table" then
		return nil
	end

	if type(p.subscriptionId) == "string" then
		return p.subscriptionId
	end

	return if type(p.gamepassId) == "string" then p.gamepassId else nil
end

function ShopMarketplace.resolveGamepassId(data, p)
	if type(data) == "table" then
		if type(data.gamepassId) == "number" then
			return data.gamepassId
		end

		if
			type(data.productId) == "number"
			and type(data.subText) == "string"
			and data.subText:lower():find("gamepass") ~= nil
		then
			return data.productId
		end
	end

	if type(p) == "table" and type(p.gamepassId) == "number" then
		return p.gamepassId
	end

	return nil
end

function ShopMarketplace.resolveProductGamepassId(data, p)
	if type(data) == "table" and type(data.gamepassId) == "number" then
		return data.gamepassId
	end

	if type(p) == "table" and type(p.gamepassId) == "number" then
		return p.gamepassId
	end

	if
		type(data) == "table"
		and type(data.productId) == "number"
		and type(data.subText) == "string"
		and data.subText:lower():find("gamepass") ~= nil
	then
		return data.productId
	end

	return nil
end

function ShopMarketplace.getProductKey(p, p2, p3)
	local subscriptionId = ShopMarketplace.resolveSubscriptionId(p)

	if subscriptionId then
		return `subscription:{subscriptionId}`
	end

	local productGamepassId = ShopMarketplace.resolveProductGamepassId(p, p2)

	if productGamepassId then
		return `gamepass:{productGamepassId}`
	end

	if type(p) == "table" and type(p.productId) == "number" then
		return `product:{p.productId}`
	end

	local cost = ShopCostUtils.normalizeCost(p3)

	if cost and type(cost.id) == "number" then
		return `product:{cost.id}`
	end

	local robuxProductId = ShopCostUtils.getRobuxProductId(p3)

	if robuxProductId then
		return `product:{robuxProductId}`
	end

	return nil
end

function ShopMarketplace.isGamepassSection(p): boolean
	local props = getProps(p) -- inferred equivalent call
	return type(p) == "table" and p.type == "Section" and props.dataName == "Gamepasses"
end

function ShopMarketplace.isGamepassForSale(p, p2, p3): boolean
	local gamepassId = ShopMarketplace.resolveGamepassId(p, p2)

	if not gamepassId then
		return true
	end

	local v = p3 and p3[`gamepass:{gamepassId}`]
	return not v or v.forSale ~= false
end

function ShopMarketplace.collectGamepassCandidates(p, p2)
	local gamepassCandidates = {}

	visitGamepassChildren(p, function(component, productId)
		local v = p2 and p2[`gamepass:{productId}`]

		if v and v.forSale == false then
			return
		end

		table.insert(gamepassCandidates, {
			key = `gamepass:{productId}`,
			productId = productId,
			infoType = Enum.InfoType.GamePass,
			component = component
		})
	end)

	return gamepassCandidates
end

function ShopMarketplace.getOffsaleGamepassSignature(p, p2)
	local v = {}

	visitGamepassChildren(p, function(_, p3)
		local v2 = p2 and p2[`gamepass:{p3}`]

		if v2 and v2.forSale == false then
			table.insert(v, (tostring(p3)))
		end
	end)

	return table.concat(v, "|")
end

function ShopMarketplace.orderGamepassCandidatesByOwnership(options, p, p2)
	local v = {}
	local result = {}

	for _, v2 in options or {} do
		local v3

		if type(v2) == "table" and p then
			v3 = p[v2.key]
		end

		local v4

		if type(v2) == "table" then
			v4 = v2.component
		end

		local ownershipItem = getProps(v4).ownershipItem -- inferred equivalent call
		local tower

		if type(ownershipItem) == "table" and ownershipItem.type == "tower" then
			tower = ownershipItem.tower or ownershipItem.name
		end

		local v5

		if type(tower) == "string" and type(p2) == "table" then
			v5 = p2[tower] ~= nil
		else
			v5 = false
		end

		if v3 and v3.owned == true or v5 then
			table.insert(v, v2)
		else
			table.insert(result, v2)
		end
	end

	for _, v2 in v do
		table.insert(result, v2)
	end

	return result
end

function ShopMarketplace.applyGamepassRecommendations(options, p)
	local v = 1
	local clones = {}

	for k, v2 in options or {} do
		local clone = table.clone(v2)
		local components = {}

		for k2, v3 in v2.components or {} do
			if ShopMarketplace.isGamepassSection(v3) then
				local clone2 = table.clone(v3)
				local children = {}

				for _, v4 in v3.children or {} do
					if ShopMarketplace.resolveGamepassId(getProps(v4), nil) then -- inferred equivalent call
						local v5 = p[v]
						v += 1

						if v5 then
							table.insert(children, v5.component)
						end
					else
						table.insert(children, v4)
					end
				end

				clone2.children = children
				components[k2] = clone2
			else
				components[k2] = v3
			end
		end

		clone.components = components
		clones[k] = clone
	end

	return clones
end

function ShopMarketplace.collectProducts(options, options2)
	local products = {}

	local function addCost(p)
		local cost = ShopCostUtils.normalizeCost(p)

		if not cost then
			return
		end

		local id = cost.id

		if id ~= nil then
			products[`product:{id}`] = { kind = "product", id = id }
		end

		local robuxProductId = ShopCostUtils.getRobuxProductId(cost)

		if robuxProductId and cost.id == nil and robuxProductId ~= nil then
			products[`product:{robuxProductId}`] = { kind = "product", id = robuxProductId }
		end
	end

	local function visit(p)
		local props = getProps(p) -- inferred equivalent call
		local gamepassId = ShopMarketplace.resolveGamepassId(props, nil)

		if type(props.gamepassId) == "string" then
			local gamepassId2 = props.gamepassId

			if gamepassId2 ~= nil then
				products[`subscription:{gamepassId2}`] = { kind = "subscription", id = gamepassId2 }
			end
		end

		local subscriptionId = props.subscriptionId

		if subscriptionId ~= nil then
			products[`subscription:{subscriptionId}`] = {
				kind = "subscription",
				id = subscriptionId
			}
		end

		if gamepassId ~= nil then
			products[`gamepass:{gamepassId}`] = { kind = "gamepass", id = gamepassId }
		end

		if not gamepassId then
			local productId = props.productId

			if productId ~= nil then
				products[`product:{productId}`] = { kind = "product", id = productId }
			end
		end

		addCost(props.cost)

		for _, v in props.costs or {} do
			addCost(v)
		end

		for _, v in p.children or {} do
			visit(v)
		end
	end

	for _, v in options or {} do
		for _, v2 in v.components or {} do
			visit(v2)
		end
	end

	for _, v in options2 or {} do
		local gamepassId = v.gamepassId

		if gamepassId ~= nil then
			products[`gamepass:{gamepassId}`] = { kind = "gamepass", id = gamepassId }
		end

		addCost(v.cost)

		for _, v2 in v.costs or {} do
			addCost(v2)
		end
	end

	return products
end

return ShopMarketplace