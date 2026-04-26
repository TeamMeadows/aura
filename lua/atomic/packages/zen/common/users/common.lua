---@class Zen: Atomic.Package
local package = current()

--- Looks for user `in cache!`
---@param id integer
---@return Zen.User?
function package.users:get(id)
  return self.database:findCached(id)
end

--- Looks for user with steam id `in cache!`
---@param steamid string
---@return Zen.User?
function package.users:getBySteamId(steamid)
  return self.database:findCachedByFilter("steamid", steamid)
end

---@param player Player
package:listen(function(player)
  local steamid = player:SteamID64()

  async(function()
    local user = package.users.database:findUnique({
      where = {
        steamid = steamid
      }
    })

    if (not user) then
      user = package.users.database:create({
        data = {
          steamid = steamid,
        }
      })
    end

    hook.Call("Zen.OnUserLoaded", player, user)
  end)
end, "PlayerInitialSpawn")

---@class Player
---@field private _zenUserId integer
local Player = FindMetaTable("Player")

---@return integer
function Player:getZenUserId()
  return self._zenUserId or 0
end

---@param id integer
function Player:setZenUserId(id)
  if (self:getZenUserId() ~= 0) then
    return
  end

  self._zenUserId = id
end