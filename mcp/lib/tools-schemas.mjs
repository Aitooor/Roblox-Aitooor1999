import { assetsTools } from "./tools-schema-assets.mjs";
import { createTools } from "./tools-schema-create.mjs";
import { gamesTools } from "./tools-schema-games.mjs";
import { infoTools } from "./tools-schema-info.mjs";
import { opsTools } from "./tools-schema-ops.mjs";

export const TOOLS = [...infoTools, ...assetsTools, ...gamesTools, ...createTools, ...opsTools];