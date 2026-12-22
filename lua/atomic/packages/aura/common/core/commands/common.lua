---@class AuraAdmin: Atomic.Package
local package = current()
local logger = package:getLogger()

---@type AuraAdmin.CommandHandler
local CommandHandler = package:getClass("CommandHandler")

package.commandHandlerInstance = new(CommandHandler)

---@param executor Player
---@param arguments string[]
concommand.Add("aura", function(executor, _, arguments)
	if (executor ~= NULL and not executor:IsSuperAdmin()) then
		return
	end

	local commandName = table.remove(arguments, 1)
	---@cast commandName string

	-- todo add errors handling (notify player)

	if (not commandName) then
		-- if executor didn't provide a command
		-- we print help of the aura

		package.help.showAboutRaw(
			"aura",
			---@diagnostic disable-next-line: access-invisible
			package._metadata.description,
			"<command> <args...>"
		)

		print("\nUse 'aura help' for more information, and `aura commands` to see available commands.")
		return
	end

	async(function()
		local isOk, err = package.commandHandlerInstance:execute(executor, commandName, arguments)

		if (not isOk) then
			print(("an error occured while executing command '%s': %s"):format(commandName, err or "n/a"))
		end
	end)
end)

package:listen(function(self)
	concommand.Remove("aura")
end, "onDisable")