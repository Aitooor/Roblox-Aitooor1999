import { ASSET_CATEGORIES, MODEL_CATEGORIES, listAssets } from "./assets.mjs";
import { EXTERNAL_KIT_CATEGORIES, listExternalKits } from "./external-kits.mjs";
import { createGame, inspectGame, refreshProject, scaffoldCapability } from "./generator.mjs";
import { listPresets, listThemes } from "./presets.mjs";
import { recommendBlueprint } from "./recommender.mjs";
import { getCapabilityDetails, listCapabilities, listGames } from "./registry.mjs";
import { shipGame, verifyProject } from "./runner.mjs";
export function jsonContent(data) {
    return { content: [{ type: "text", text: JSON.stringify(data, null, 2) }] };
}

export function executeTool(name, args, repoRoot) {
    switch (name) {
        case "list_capabilities":
            return jsonContent({ capabilities: listCapabilities(repoRoot) });
        case "get_capability_details":
            return jsonContent(getCapabilityDetails(repoRoot, args?.id));
        case "list_presets":
            return jsonContent({ presets: listPresets() });
        case "recommend_blueprint":
            return jsonContent(recommendBlueprint(args?.idea));
        case "list_themes":
            return jsonContent({ themes: listThemes() });
        case "list_assets":
            return jsonContent({
                assets: listAssets(args),
                categories: ASSET_CATEGORIES,
                modelCategories: MODEL_CATEGORIES,
            });
        case "list_external_kits":
            return jsonContent({
                kits: listExternalKits(args),
                categories: EXTERNAL_KIT_CATEGORIES,
            });
        case "list_games":
            return jsonContent({ games: listGames(repoRoot) });
        case "inspect_game":
            return jsonContent(inspectGame(repoRoot, args?.game));
        case "scaffold_capability":
            return jsonContent(scaffoldCapability(repoRoot, args));
        case "create_game":
            return jsonContent(createGame(repoRoot, args));
        case "refresh_project":
            return jsonContent(refreshProject(repoRoot, args?.game));
        case "verify_project": {
            const res = verifyProject(repoRoot);
            return { ...jsonContent(res), isError: !res.ok };
        }
        case "ship_game": {
            const res = shipGame(repoRoot, args ?? {});
            return { ...jsonContent(res), isError: !res.ok };
        }
        default:
            throw new Error(`Unknown tool '${name}'`);
    }
}