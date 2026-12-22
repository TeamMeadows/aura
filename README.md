<div align="center">
  <img src=".github/assets/logo.png"/>
  <h1 align="center">Aura Admin</h1>

  <img src="https://img.shields.io/github/actions/workflow/status/TeamMeadows/aura/build.yml">
  <img src="https://img.shields.io/github/release/TeamMeadows/aura.svg">
  <img src="https://img.shields.io/github/issues/TeamMeadows/aura.svg">
  <img src="https://img.shields.io/github/license/TeamMeadows/aura.svg">

  [<kbd> <br> Download <br> </kbd>][Download] | [<kbd> <br> Getting Started <br> </kbd>][Getting Started]
</div>

[Download]: https://github.com/TeamMeadows/aura/releases/latest
[Getting Started]: https://deepwiki.com/TeamMeadows/aura/1.2-quick-start-guide
[Atomic Framework]: https://github.com/TeamMeadows/atomic-framework

Aura Admin is an administration system for Garry's Mod.

## Table of contents
- [Usage](#usage)
- [Built-in commands](#built-in-commands)
- [Ideology](#ideology)
- [Developer reference](#developer-reference)

# Usage
After installation, you can use the `aura` command in the server console.\
In accordance with the [Ideology](#ideology) of this project, interacting with Aura Admin through the client console is not available.

```sh
] aura

aura - Admin mod by Team Meadows
Usage: aura <command> <args...>

Use 'aura help' for more information.
```

## Built-in commands
Aura Admin provides a few convenient commands out of the box.

### conf
The `conf` command allows you to manage the configuration of installed packages.
```sh
] aura conf team.meadows.aura chatCommandsEnabled true
```

### help
The `help` command shows you how to interact with specified command.
```sh
] aura help conf

conf - configure package settings
Usage: aura conf <package-id> <key> <value>
```

# Ideology
Aura Admin is a regular admin mod but built enterly on [Atomic Framework] and [MeadowsORM](https://github.com/TeamMeadows/orm) technologies. It follows these principles:
- **MySQL-first**: Aura Admin primarily relies on [MySQL], as MeadowsORM currently supports only MySQL.
- **No client-side footprint**: The core package (`team.meadows.aura`) does not send any files to clients or share any files through the [SHARED](todo-link) realm.
  - Users cannot interact with the admin system through commands.
  - Users cannot discover which commands or admin groups are available on the server.
  - Users cannot tell that Aura Admin is installed on the server (unless the `aura-ui` package (or others that relies on core package) is installed).

# Developer reference
As Aura built on [Atomic Framework], you can just use `YourPackage:command()` method to declare a new command,
or get an instance of already existing one.

```lua
---@class YoursPackage: Atomic.Package
local package = current()

package:command("name", "yourspackage.permission")
  :argument("target", "player")
  :argument("message", "string", isOptional)
  :onExecute(function(executor, arguments)
    local target = arguments.target -- type(target) == userdata (Player)
    local message = arguments.message -- type(message) == string
  end)
```

> [!WARNING]
> Aura Admin mod is currently under active development.
> It is still very much a work in progress, and you really shouldn’t use it.

---

<a href="https://github.com/TeamMeadows/atomic-framework">
  <p align="center">
    <img width="25%" src="https://github.com/TeamMeadows/atomic-framework/blob/develop/assets/badges/dark/powered.png?raw=true"/>
    <img width="25%" src="https://github.com/TeamMeadows/atomic-framework/blob/develop/assets/badges/dark/ecosystem.png?raw=true"/>
  </p>
</a>