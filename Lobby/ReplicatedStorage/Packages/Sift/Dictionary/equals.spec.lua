return function()
	local equals = require(script.Parent.equals)

	it("should return true if the dictionaries are equal", function()
		expect(equals({ hello = "world", goodbye = "world" }, { hello = "world", goodbye = "world" })).to.equal(true)
	end)

	it("should return false if the dictionaries are not equal", function()
		expect(equals({ hello = "world", goodbye = "world" }, {
			hello = "world",
			goodbye = "world2"
		})).to.equal(false)
	end)

	it("should return false for nested dictionaries", function()
		expect(equals({
			hello = "world",
			goodbye = { world = "hello" }
		}, {
			hello = "world",
			goodbye = { world = "hello" }
		})).to.equal(false)
	end)
end