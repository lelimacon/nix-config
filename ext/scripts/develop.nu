#!/usr/bin/env nu

# Develop utility.
# `develop <path>` prompts for a devShell, `develop <path> <shell>` enters it,
# `develop <path> <shell> <command> ...` runs the command in it.
# `<path>` is a flake, or a nix file/directory exposing `devShells.<name>`.
export def --wrapped main [path: string, shell?: string, ...command: string] {
    if ($shell != null) {
        if ($command | is-empty) {
            print $"Entering (ansi green)($shell)(ansi reset)..."
            nix develop ...(shell-ref $path $shell)
        } else {
            nix develop ...(shell-ref $path $shell) --command ...$command
        }
        return
    }

    let devShells = list-shells $path

    if ($devShells | is-empty) {
        print $"(ansi grey)No devShells found. Exiting.(ansi reset)"
        exit
    }

    let devShell = prompt-shell $devShells

    if ($devShell == null) {
        print $"(ansi grey)No devShell selected. Exiting.(ansi reset)"
        exit
    }

    print $"Entering (ansi green)($devShell.name)(ansi reset)..."

    nix develop ...(shell-ref $path $devShell.name)
}

# Show help.
def "main help" [] {
    help commands main
}

def is-flake [path: string] {
    ($path | path join "flake.nix" | path exists)
}

# `nix develop` arguments selecting a devShell.
def shell-ref [path: string, shell: string] {
    if (is-flake $path) {
        [--no-write-lock-file $"path:($path)#($shell)"]
    } else {
        [--file $path $"devShells.($shell)"]
    }
}

def prompt-shell [devShells: list<record>] {
    # Build options.
    let options = ($devShells | insert display { |row|
        $"(ansi green)($row.name)(ansi reset) ((ansi cyan)($row.system)(ansi reset)) - ($row.description)"
    })

    # Show menu.
    let selectedLine = ($options.display | input list --fuzzy "Select devShell:")

    if ($selectedLine != null) {
        let selectedShell = ($options | where display == $selectedLine | first)

        return $selectedShell
    }

    return null
}

def list-shells [path: string] {
    if not (is-flake $path) {
        # { "devShell": description }
        let describe = 'builtins.mapAttrs (_: s: s.meta.description or s.description or null)'
        let shells = (nix eval --json --file $path devShells --apply $describe err> /dev/null | from json)
        if ($shells | is-empty) {
            print $"(ansi grey)No nix file found. Exiting(ansi reset)"
            exit
        }
        let system = (nix eval --impure --raw --expr builtins.currentSystem)
        return (
            $shells
            | items { |name, description| { system: $system, name: $name, description: $description } }
            | where { $in.description != null }
        )
    }

    let flakeInfo = nix flake show --no-write-lock-file $"path:($path)" --json err> /dev/null | from json
    if ($flakeInfo | is-empty) {
        print $"(ansi grey)Flake not found. Exiting(ansi reset)"
        exit
    }

    # { "system"."devShell".{ description, name, type } }
    let devShells = (
        $flakeInfo.devShells |
        | items { |system, shells|
            $shells
                #| filter { $in.description != null }
                | items { |shellName, details|
                    {
                        system: $system,
                        name: $shellName,
                        description: ($details | get -o description)
                    }
            }
        }
        | flatten
        | where { $in.description != null }
    )

    $devShells
}
