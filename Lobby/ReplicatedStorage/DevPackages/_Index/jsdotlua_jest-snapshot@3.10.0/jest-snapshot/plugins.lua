local mockSerializer = require(script.Parent:WaitForChild("mockSerializer"))

require(script.Parent.Parent:WaitForChild("pretty-format"))

local prettyformat = require(script.Parent.Parent:WaitForChild("pretty-format"))
local plugins = prettyformat.plugins

local serializers = {
	mockSerializer,
	plugins.AsymmetricMatcher,
	plugins.ReactElement,
	plugins.ReactTestComponent,
	plugins.RobloxInstance
}
local Plugins = {}

function Plugins.addSerializer(p)
	table.insert(serializers, 1, p)
end

function Plugins.getSerializers()
	return serializers
end

return Plugins