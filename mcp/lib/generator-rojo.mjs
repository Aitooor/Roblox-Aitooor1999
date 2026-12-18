// Rojo project tree builder.

import { existsSync } from "node:fs";
import path from "node:path";

export function buildRojoProject(repoRoot, name, slug, capabilities) {
    const realmCaps = (realm) => {
        const out = {};
        for (const cap of capabilities) {
            if (existsSync(path.join(repoRoot, "src", "framework", "capabilities", cap, realm))) {
                out[cap] = { $path: `../src/framework/capabilities/${cap}/${realm}` };
            }
        }
        return out;
    };

    return {
        name,
        tree: {
            $className: "DataModel",
            Lighting: {
                $className: "Lighting",
                $properties: {
                    Technology: "ShadowMap",
                },
            },
            ReplicatedStorage: {
                $className: "ReplicatedStorage",
                Framework: {
                    $className: "Folder",
                    Core: { $path: "../src/framework/core" },
                    Platform: { $path: "../src/framework/platform/shared" },
                    Capability: {
                        $className: "Folder",
                        ...realmCaps("shared"),
                    },
                },
                Games: {
                    $className: "Folder",
                    [name]: { $path: `../src/games/${slug}/shared` },
                },
            },
            ServerScriptService: {
                $className: "ServerScriptService",
                Framework: {
                    $className: "Folder",
                    Platform: { $path: "../src/framework/platform/server" },
                    Capability: {
                        $className: "Folder",
                        ...realmCaps("server"),
                    },
                },
                Games: {
                    $className: "Folder",
                    [name]: { $path: `../src/games/${slug}/server` },
                },
            },
            StarterPlayer: {
                StarterPlayerScripts: {
                    $className: "StarterPlayerScripts",
                    Framework: {
                        $className: "Folder",
                        Platform: { $path: "../src/framework/platform/client" },
                        Capability: {
                            $className: "Folder",
                            ...realmCaps("client"),
                        },
                    },
                    Games: {
                        $className: "Folder",
                        [name]: { $path: `../src/games/${slug}/client` },
                    },
                },
            },
        },
    };
}
