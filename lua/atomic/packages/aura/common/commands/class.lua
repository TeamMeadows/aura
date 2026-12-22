---@class AuraAdmin: Atomic.Package
local package = current()

---@class AuraAdmin.CommandHandler: Atomic.Class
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

	if (executor ~= NULL and not package.group:playerHasAccess(executor, permission)) then
		return false, "no_permission"
	end

	local isOk, arguments = self:validateCommandArguments(executor, command, rawArguments or {})

	if (not isOk) then
		---@cast arguments string
		return false, arguments or "bad_arguments"
	end

	---@cast arguments table<string, Atomic.Command.ArgumentTypes>
	local handle = command:execute(executor, arguments)

	if (not handle) then
		return false, "unknown_error"
	end

	return handle()
end

---@param text string
---@return boolean, string | string[]
function CommandHandler:parseTextCommand(text)
	todo()
end

local playerNotFound = "player_not_found"
---@type table<Atomic.Command.ArgumentKind, fun(input: string, executor: Player): boolean, Atomic.Command.ArgumentTypes?>
local transformators = {
	number = function(input)
		local value = tonumber(input)
		return value ~= nil, value == nil and "invalid_value" or value
	end,
	string = function(input)
	  return true, input
	end,
	boolean = function(input)
		return true, tobool(input)
	end,
	-- input examples
	-- 6h5m
	-- 12h30min
	-- 1y
	-- 300 (5 minutes)
	-- permament (perm, perma) (alias of 0)
	time = function(input)
	end,
	steamid = function(input)
	end,
	player = function(input, executor)
		local inputLen = utf8.len(input)

		if (input == "^") then
			return true, { executor }
		elseif (input == "*") then
			return true, player.GetAll()
		elseif (input:sub(1, 5):lower() == "steam") then
			local player = player.GetBySteamID(input)
			return player ~= nil, player or playerNotFound
		elseif (input:sub(1, 1) == "7" and inputLen >= 17 and inputLen <= 21) then
			local player = player.GetBySteamID64(input)
			return player ~= nil, player or playerNotFound
		end

		local players = {}

		local preparedInput = input:Trim():lower()
		---@param player Player
		for i, player in player.Iterator() do
			local lower = player:Name():Trim():lower()

			if (utf8.sub(lower, 1, inputLen) == preparedInput) then
				players[#players + 1] = player
			end
		end

		return #players > 0, #players == 0 and playerNotFound or players
	end
}

---@param executor Player
---@param argument string
---@param argumentType Atomic.Command.ArgumentKind
---@return boolean, (Atomic.Command.ArgumentTypes | string)?
local function transformArgument(executor, argument, argumentType)
	local transformator = transformators[argumentType]

	if (not transformator) then
		return false, "unknown_argument_type"
	end

	return transformator(argument:Trim(), executor)
end

---@private
---@param executor Player
---@param command Atomic.Command
---@param rawArguments string[]
---@return boolean, string | table<string, Atomic.Command.ArgumentTypes> ?
function CommandHandler:validateCommandArguments(executor, command, rawArguments)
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

		local isOk, result = transformArgument(executor, value, argument.kind)

		if (not isOk) then
			---@cast result string
			return false, result
		end

		arguments[argument.name] = result
	end

	return true, arguments
end