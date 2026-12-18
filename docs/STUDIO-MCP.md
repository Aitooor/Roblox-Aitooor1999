# Roblox Studio MCP

Roblox Studio can expose an MCP server so an AI client can drive the open place (open/save
places, run code, read the output). Official docs: <https://create.roblox.com/docs/studio/mcp>

## The server

Studio's MCP server runs locally from the Roblox install directory, over stdio (there is no
network port to open):

```
cmd.exe /c cd /d %LOCALAPPDATA%\Roblox && .\mcp.bat
```

## Client config

Any MCP-capable client that accepts stdio servers can use it:

```json
{
  "mcpServers": {
    "Roblox_Studio": {
      "command": "cmd.exe",
      "args": ["/c", "cd /d %LOCALAPPDATA%\\Roblox && .\\mcp.bat"]
    }
  }
}
```

The exact file and key depend on the client (`mcpServers` is the common shape). Restart the
client or session after adding it: an MCP server cannot be loaded mid-session.

## Working rules

- `save_place` before `close_place`; never close an unsaved place.
- Close any open `.rbxlx` before running `./scripts/verify.sh` (Rojo writes the build).
- Treat the place as production data: no destructive edit without a git backup of the source,
  and no secrets in the place.
- Studio MCP controls the open place; only connect clients and agents you trust.

## Without Studio MCP

Everything here is code-first: edit the Luau, build with Rojo and run the verify gate. Studio is
just the viewer and the publisher, so no task depends on the MCP.
