---@class AuraAdmin: Atomic.Package
local package = current()

package.help = {}

--- Prints command description & usage in the server console
---@param command string
function package.help.showAbout(command)
  local commandInstance = atomic.command.get(command)

  if (not commandInstance) then
    return print("no command found")
  end

  local arguments = commandInstance:getArguments()
  local usage = package.help.getUsageArguments(arguments)

  package.help.showAboutRaw(
    "aura " .. commandInstance:getName(),
    commandInstance:getDescription(),
    usage
  )
end

---@param arguments Atomic.Command.Argument[]
---@return string
function package.help.getUsageArguments(arguments)
  local usage = ""

  if (#arguments > 0) then
    ---@param argument Atomic.Command.Argument
    for index, argument in ipairs(arguments) do
      usage = usage .. ("<" .. argument.name .. ">") .. (index ~= #argument and " " or "")
    end
  end

  return usage
end

---@param name string
---@param description? string
---@param usageargs string
function package.help.showAboutRaw(name, description, usageargs)
  print(name .. " - " .. (description or "no description provided"))
  print("Usage: " .. name .. " " .. usageargs)
end

package:command("help", "aura.help")
  :argument("command", "string")
  :description("Displays a description of the command and how to use it")
  :onExecute(function(executor, arguments)
    if (executor ~= NULL) then
      return
    end

    ---@diagnostic disable-next-line
    package.help.showAbout(arguments.command)
  end)

package:command("commands", "aura.showcmd", 5)
  :onExecute(function(executor)
    if (executor ~= NULL) then
      return
    end

    local commands = atomic.command._storage

    print("Available commands:")

    local count = 0

    ---@param command Atomic.Command
    for i, command in pairs(commands) do
      print("\t" .. command:getName() .. "\t" .. (command:getDescription() or "no description provided"))
      count = count + 1
    end

    print("\n" .. count .. " commands available.")
  end)