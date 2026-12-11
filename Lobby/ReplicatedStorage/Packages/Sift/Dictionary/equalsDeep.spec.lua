return function()
	local equalsDeep = require(script.Parent.equalsDeep)

	it("should return true if the dictionaries are equal", function()
		expect(equalsDeep({ hello = "world", goodbye = "world" }, {
			hello = "world",
			goodbye = "world"
		})).to.equal(true)
	end)

	it("should return false if the dictionaries are not equal", function()
		expect(equalsDeep({ hello = "world", goodbye = "world" }, {
			hello = "world",
			goodbye = "world2"
		})).to.equal(false)
	end)

	it("should return true for nested dictionaries", function()
		local v = {
			hello = "world",
			goodbye = { world = "hello" }
		}
		expect(equalsDeep(v, {
			hello = "world",
			goodbye = { world = "hello" }
		})).to.equal(true)
		expect(equalsDeep(v, {
			hello = "world",
			goodbye = { world = "world" }
		})).to.equal(false)
	end)
end