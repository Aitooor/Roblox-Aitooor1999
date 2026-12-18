import { readFileSync } from "node:fs";
import path from "node:path";
import { PROMPTS, RESOURCES, buildGamePromptText } from "./server-data.mjs";
import { executeTool } from "./tools-exec.mjs";
import { TOOLS } from "./tools-schemas.mjs";
export function handleRequest(msg, repoRoot) {
    if (!msg || typeof msg !== "object") {
        return { jsonrpc: "2.0", id: null, error: { code: -32600, message: "Invalid Request" } };
    }
    const { id, method, params } = msg;

    // Notifications require no response.
    if (id === undefined || id === null) {
        return null;
    }

    try {
        switch (method) {
            case "initialize":
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        protocolVersion: params?.protocolVersion ?? "2024-11-05",
                        capabilities: { tools: {}, resources: {}, prompts: {} },
                        serverInfo: { name: "roblox-gamefactory", version: "1.0.0" },
                    },
                };
            case "ping":
                return { jsonrpc: "2.0", id, result: {} };
            case "tools/list":
                return { jsonrpc: "2.0", id, result: { tools: TOOLS } };
            case "tools/call": {
                try {
                    return {
                        jsonrpc: "2.0",
                        id,
                        result: executeTool(params?.name, params?.arguments ?? {}, repoRoot),
                    };
                } catch (err) {
                    return {
                        jsonrpc: "2.0",
                        id,
                        result: {
                            content: [{ type: "text", text: err instanceof Error ? err.message : String(err) }],
                            isError: true,
                        },
                    };
                }
            }
            case "resources/list":
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        resources: RESOURCES.map(({ uri, name, description, mimeType }) => ({ uri, name, description, mimeType })),
                    },
                };
            case "resources/read": {
                const res = RESOURCES.find((r) => r.uri === params?.uri);
                if (!res) {
                    return { jsonrpc: "2.0", id, error: { code: -32002, message: `Resource not found: ${params?.uri}` } };
                }
                const text = readFileSync(path.join(repoRoot, res.filePath), "utf8");
                return {
                    jsonrpc: "2.0",
                    id,
                    result: { contents: [{ uri: res.uri, mimeType: res.mimeType, text }] },
                };
            }
            case "prompts/list":
                return { jsonrpc: "2.0", id, result: { prompts: PROMPTS } };
            case "prompts/get": {
                if (params?.name !== "build_game_from_idea") {
                    return { jsonrpc: "2.0", id, error: { code: -32602, message: `Unknown prompt: ${params?.name}` } };
                }
                const idea = params?.arguments?.idea ?? "Original Game";
                return {
                    jsonrpc: "2.0",
                    id,
                    result: {
                        description: PROMPTS[0].description,
                        messages: [{ role: "user", content: { type: "text", text: buildGamePromptText(idea) } }],
                    },
                };
            }
            default:
                return { jsonrpc: "2.0", id, error: { code: -32601, message: `Method not found: ${method}` } };
        }
    } catch (err) {
        return {
            jsonrpc: "2.0",
            id,
            error: { code: -32603, message: err instanceof Error ? err.message : String(err) },
        };
    }
}