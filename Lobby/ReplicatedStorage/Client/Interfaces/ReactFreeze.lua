local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local v = {
	andThen = function() end
}

local function Suspender(p)
	if not p.freeze then
		return createElement(React.Fragment, nil, p.children)
	end

	error(v)
end

return table.freeze({
	Freeze = function(props)
		return createElement(React.Suspense, {
			fallback = props.placeholder or createElement(React.Fragment)
		}, {
			Suspender = createElement(Suspender, { freeze = props.freeze }, props.children)
		})
	end
})