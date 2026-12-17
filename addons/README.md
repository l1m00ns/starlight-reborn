## Addon System for Starlight Reborn

Allows you to load community-made systems and functions into your script when using Starlight.
Requires an environment with `getgenv()`.

### Usage

Boot the Addon Library after loading Starlight:

```luau
local StarlightAddons = loadstring(game:HttpGet("https://raw.nebulasoftworks.xyz/starlight-gen2/addon-module"))()
```

> This loader URL points to the original Nebula Softworks host. Starlight Reborn does not host an addon loader. If you distribute Starlight Reborn, host your own copy of the loader and update the URL.

Now you can load any addon using:

```luau
-- Variable is optional
local myAddon = StarlightAddons:LoadAddon("@creator/addon_name_here")
```

### Creating Your Own Addon

To create addons for the Starlight ecosystem, first [create a fork](https://github.com/l1m00ns/starlight-reborn/fork) of the repository.

If this is your first addon, create a new sub-folder in `addons` with your **GitHub username**. For example, `@yourname`. If you have done this before, skip this step.

Now write your addon in a `.luau` file within that sub-folder. The format must be:

```luau
return function(Starlight)
    -- Write anything you want in this addon.
    -- The Starlight variable is the user's Library.

    -- Optional: return a module if your addon exposes functions.
    return module
end
```

Then open a pull request on [the Starlight Reborn repository](https://github.com/l1m00ns/starlight-reborn/) with your changes committed.

For the pull request to be accepted:

- No unrelated modifications must be made.
- The addon must work.
- Add a Markdown file next to your addon to document what it does. It acts like a README for your addon.

> [!IMPORTANT]
> Commit only when you have made significant changes, are ready to push and open a pull request, and are confident that everything works.
> Keep pull requests focused on your addon files under `addons/`.

More details: [Addons Guide](../docs/Addons.md) · [Documentation Index](../docs/README.md) · [Contributing Guide](../CONTRIBUTING.md)
