---@class Zen: Atomic.Package
local package = current()
local configuration = package:getConfiguration()

---@class Zen.CommandModule: Zen.Module
local CommandModule = package.module:new("command")
CommandModule.prefix = "/"

---@private
---@param sender Player
---@param text string
---@param teamChat boolean
function CommandModule:handler(sender, text, teamChat)

end

configuration:subscribe(function(isEnabled)
  if (isEnabled) then
    CommandModule:listen(CommandModule.handler, "PlayerSay")
  else
    CommandModule:unlisten("PlayerSay")
  end
end, "chatCommandsEnabled")