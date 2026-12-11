return function()
	local merge = require(script.Parent.merge)
	local None = require(script.Parent.Parent.None)

	it("should combine two or more dictionaries, where the last value overrides previous", function()
		local v = merge({ hello = "roblox", goodbye = "world" }, { hello = "hello" })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("hello")
		expect(v.goodbye).to.equal("world")
	end)

	it("should not modify the original dictionaries", function()
		local defaults = { hello = "roblox", goodbye = "world" }
		local v = { hello = "hello" }

		merge(defaults, v)

		expect(defaults).to.be.a("table")
		expect(v).to.be.a("table")

		expect(defaults.hello).to.equal("roblox")
		expect(v.hello).to.equal("hello")
	end)

	it("should accept nil values", function()
		local defaults = { hello = "roblox", goodbye = "world" }

		local v = merge(defaults, nil)
		local v2 = merge(nil, defaults)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")

		expect(v2).to.be.a("table")

		expect(v2.hello).to.equal("roblox")
		expect(v2.goodbye).to.equal("world")
	end)

	it("should remove values set to None", function()
		local v = merge({ hello = "roblox", goodbye = "world" }, { goodbye = None })

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal(nil)
	end)
end