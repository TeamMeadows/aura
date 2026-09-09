---@class Zen: Atomic.Package
local package = current()

---@class Zen.CommandHandler: Atomic.Class
local CommandHandler = package:class("CommandHandler")

---@async
---@param executor Player
---@param commandName string
---@param rawArguments? string[]
---@return boolean, string?
function CommandHandler:execute(executor, commandName, rawArguments)
	local command = atomic.command.get(commandName)

	if (not command or not command:isEnabled()) then
	  return false, "command_not_found"
	end

	local permission = command:getPermission()

	if (not package.group:playerHasAccess(executor, permission)) then
		return false, "no_permission"
	end

	local isOk, arguments = self:validateCommandArguments(command, rawArguments or {})

	if (not isOk) then
		---@cast arguments string
		return false, arguments or "bad_arguments"
	end

	---@cast arguments table<string, Atomic.Command.ArgumentTypes>
	local handle = command:execute(executor, arguments)

	if (not handle) then
		return false, "unknown_error"
	end

	print(pcall(handle))
	return handle()
end

---@param text string
---@return boolean, string | string[]
function CommandHandler:parseTextCommand(text)
	todo()
end

---@param argument any
---@param argumentType Atomic.Command.ArgumentKind
---@return boolean, string | Atomic.Command.ArgumentTypes
local function prepareArgument(argument, argumentType)
	return todo()
end

---@private
---@param command Atomic.Command
---@param rawArguments string[]
---@return boolean, string | table<string, Atomic.Command.ArgumentTypes> ?
function CommandHandler:validateCommandArguments(command, rawArguments)
	local arguments = {}

	---@param argument Atomic.Command.Argument
	for index, argument in ipairs(command:getArguments()) do
		local value = rawArguments[index]

		if (not value) then
			if (argument.isOptional) then
				break
			end

			return false, "missing_argument"
		end

		local isOk, result = prepareArgument(value, argument.kind)

		if (not isOk) then
			---@cast result string
			return false, result
		end

		arguments[argument.name] = result
	end

	return true, arguments
end