local CustomConsole = require(script.Parent:WaitForChild("CustomConsole"))
local default = CustomConsole.default

local object = setmetatable({}, { __index = default })
object.__index = object

function object.new(...)
	return (setmetatable(default.new(...), object))
end

function object.assert(_) end
function object.debug(_) end
function object.dir(_) end
function object.error(_) end
function object.info(_) end
function object.log(_) end
function object.time(_) end
function object.timeEnd(_) end
function object.timeLog(_) end
function object.trace(_) end
function object.warn(_) end
function object.group(_) end
function object.groupCollapsed(_) end
function object.groupEnd(_) end

return { default = object }