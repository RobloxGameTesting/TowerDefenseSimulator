return function()
	local removeValues = require(script.Parent.removeValues)

	it("should return a new dictionary with the given values removed", function()
		local v = removeValues({ hello = "world", goodbye = "world", cat = "meow", dog = "woof" }, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal(nil)
		expect(v.goodbye).to.equal(nil)
		expect(v.cat).to.equal("meow")
		expect(v.dog).to.equal("woof")
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "world", goodbye = "world", cat = "meow", dog = "woof" }

		removeValues(v, "world")

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("world")
		expect(v.goodbye).to.equal("world")
		expect(v.cat).to.equal("meow")
		expect(v.dog).to.equal("woof")
	end)
end