# Addons

Starlight Reborn keeps the addon format from Starlight Gen2.

- Addon folder: [`addons/`](../addons/)
- Addon documentation: [addons/README.md](../addons/README.md)

## Addon Format

An addon is a `.luau` file inside a folder named after your GitHub username:

```text
addons/@yourname/my_addon.luau
```

The file must return a function that takes the `Starlight` library:

```luau
return function(Starlight)
    local module = {}

    function module.Hello()
        Starlight:Notify({ Title = "Hello from an addon!" })
    end

    return module
end
```

The addon loader is available in `addons/README.md`. The loader URL there points to the original Nebula Softworks host. If you distribute Starlight Reborn, host your own copy of the addon loader and update the URL in your script.

## Contributing an Addon

1. Fork the repository: https://github.com/l1m00ns/starlight-reborn/fork
2. Add your folder and `.luau` file under `addons/`.
3. Add a `.md` file next to your addon to document what it does.
4. Open a pull request against `main`: https://github.com/l1m00ns/starlight-reborn/pulls

Keep addon pull requests focused on the addon files only. Do not change the core library in an addon pull request.

## Next Steps

- [Contributing Guide](../CONTRIBUTING.md)
- [Addons README](../addons/README.md)
