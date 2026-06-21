---@type PackageMeta
return {
  id = "team.meadows.zen",
  title = "Zen",
  description = "Admin system with CAMI compatibility",
  icon = "https://github.com/TeamMeadows/zen/raw/develop/assets/logo.png",
  version = "1.0.0-alpha.1+development",
  kind = "system",
  files = {
    dir = "common",
    -- client = {
    --   "modules/menu/common",
    -- },
    -- shared = {
    --   "modules/menu/shared"
    -- },
    server = {
      "groups/class",
      "groups/common",
      "groups/permissions",
      "users/class",
      "users/common",
      "modules/class",
      "modules/common",
    --   "modules/ban/module",
    --   "modules/mute/module",
    --   "modules/kick/module",
      "modules/noclip/module",

      "modules/command/module",
    --   "modules/menu/server"
    }
  },
  dependencies = {
    client = {
      ["team.meadows.ui"] = "^1.0.0"
    },
    shared = {
      atomic = "^1.0.0-alpha.3",
      ["io.glua.cami"] = "*",
    },
    server = {
      ["team.meadows.orm"] = "^1.0.0",
      ["team.meadows.playertimer-api"] = "^1.0.0-alpha.1"
    }
  },
  language = {
    en = {
      ["kicked"] = "Administrator %s (%s) has been kicked you out of server for `%s`.",
      ["ban.kick_message"] = "You have been banned from the server.\n\nAdministrator: %s (%s)\nReason: %s\nUnban in: %s",
      ["never"] = "never",
      ["date"] = "%d.%m.%Y at %H:%M",

      -- Menu
      ["menu.home"] = "Homepage",
      ["menu.players"] = "Players",
      ["menu.groups"] = "Groups",
      ["menu.bans"] = "Bans",
      ["menu.logs"] = "Logs",
      ["menu.settings"] = "Settings",
    },
    ru = {
      ["kicked"] = "Администратор %s (%s) кикнул вас с сервера по причине `%s`.",
      ["ban.kick_message"] = "Вы получили блокировку на сервере.\n\nАдминистратор: %s (%s)\nПричина: %s\nРазблокировка через: %s",
      ["never"] = "никогда",
      ["date"] = "%d.%m.%Y в %H:%M",

      -- Menu
      ["menu.home"] = "Домашняя страница",
      ["menu.users"] = "Игроки",
      ["menu.groups"] = "Группы",
      ["menu.bans"] = "Блокировки",
      ["menu.logs"] = "Логи",
      ["menu.settings"] = "Настройки",
    }
  },
  configuration = {
    server = {
      chatCommandsEnabled = {
        default = true,
        description = "Is Zen Admin mod will be watching chat for commands",
        type = "boolean",
      }
    }
  }
}