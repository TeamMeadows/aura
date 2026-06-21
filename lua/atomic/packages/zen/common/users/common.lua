---@class Zen: Atomic.Package
local package = current()

---@type Zen.User
local User = package:getClass("User")

--- Looks for user `in cache!`
---@param id integer
---@return Zen.User?
function package.users:get(id)
  local cache = self.database:getCache()
  return cache:get(id)
end

--- Looks for user with steam id `in cache!`
---@param steamid string
---@return Zen.User?
function package.users:getBySteamId(steamid)
  local cache = self.database:getCache()
  return cache:find("steam_id", steamid)
end

---@param player Player
package:listen(function(self, player)
  local steamid = player:SteamID()
  ---@diagnostic disable-next-line
  local nick = player.SteamName and player:SteamName()
    or player:Nick()

  async(function()
    local user = package.users.database:findUnique({
      where = {
        steam_id = steamid
      },
      cache = true
    })

    if (not user) then
      user = package.users.database:create({
        data = {
          steam_id = steamid,
          nickname = nick
        },
        cache = true
      })

      if (not user or not isInstanceOf(user, User)) then
        return self.logger:err("failed to register new user %s", player)
      end
    end

    if (not IsValid(player)) then
      return
    end

    if (user:getNickname() ~= nick) then
      -- updating user nickname
      async(function()
        package.users.database:update({
          where = {
            steam_id = steamid
          },
          data = {
            nickname = nick
          },
          returning = false
        })
      end)

      user:setNicknameInternal(nick)
    end

    hook.Run("Zen.OnUserLoaded", player, user)
  end)
end, "PlayerInitialSpawn")

gameevent.Listen("player_changename")
package:listen(function(self, data)
  local playerId = data.userid
  local newName = data.newname

  local player = Player(playerId)

  if (not IsValid(player)) then
    return
  end

  async(function()
    local cache = package.users.database:getCache()
    local user = cache:get(player:getZenUserId())

    if (not user) then
      return
    end

    user:setNicknameInternal(newName)

    package.users.database:update({
      where = {
        steam_id = player:SteamID(),
      },
      data = {
        nickname = newName
      },
      returning = false
    })
  end)
end, "player_changename")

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