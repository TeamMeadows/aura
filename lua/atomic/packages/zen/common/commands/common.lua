---@class Zen: Atomic.Package
local package = current()

---@type Zen.CommandHandler
local CommandHandler = package:getClass("CommandHandler")

--if (not package.commandHandlerInstance) then
	package.commandHandlerInstance = new(CommandHandler)
--end


---@param self Zen
---@param executor Player
---@param text string
package:listen(function(self, executor, text)
	local isOk, result = self.commandHandlerInstance:parseTextCommand(text)

	if (not isOk) then
		---@cast result string
		return -- todo notifies
	end

	---@cast result string[]
	local commandName = table.remove(result, 1)
	---@cast commandName string

	async(function()
		-- todo add errors handling (notify player)
	  local isOk, err = self.commandHandlerInstance:execute(executor, commandName, result)
	end)
end, "PlayerSay")

package:listen(function(self)
	concommand.Remove("zen")
end, "onDisable")

---@param executor Player
---@param commandName string
---@param arguments string[]
concommand.Add("zen", function(executor, _, arguments)
	local commandName = table.remove(arguments, 1)

	-- todo add errors handling (notify player)

	if (not commandName) then
		return
	end

	async(function()
		local isOk, err = package.commandHandlerInstance:execute(executor, commandName, arguments)
	end)
end)