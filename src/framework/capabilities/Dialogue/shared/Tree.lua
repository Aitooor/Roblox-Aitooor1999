--!strict
-- Pure branching dialogue tree definitions and traversal helpers.

export type Choice = { Label: string, NextId: string? }
export type Node = { Id: string, Speaker: string, Text: string, Choices: { Choice } }
export type Tree = { StartId: string, Nodes: { [string]: Node } }

local Tree = {}

function Tree.defaultTree(): Tree
    return {
        StartId = "intro",
        Nodes = {
            intro = {
                Id = "intro",
                Speaker = "Guide",
                Text = "Welcome, traveler! What brings you to these islands?",
                Choices = {
                    { Label = "Tell me about this world", NextId = "lore" },
                    { Label = "Any survival tips?", NextId = "tips" },
                    { Label = "Goodbye", NextId = nil },
                },
            },
            lore = {
                Id = "lore",
                Speaker = "Guide",
                Text = "Ancient storms reshape the land with every passing cycle.",
                Choices = {
                    { Label = "Ask for survival tips", NextId = "tips" },
                    { Label = "Back to start", NextId = "intro" },
                },
            },
            tips = {
                Id = "tips",
                Speaker = "Guide",
                Text = "Watch the sky and gather supplies before nightfall.",
                Choices = {
                    { Label = "Back to start", NextId = "intro" },
                    { Label = "Thanks, goodbye", NextId = nil },
                },
            },
        },
    }
end

function Tree.nodeOf(tree: Tree, id: string): Node?
    if type(tree) ~= "table" or type(tree.Nodes) ~= "table" or type(id) ~= "string" then
        return nil
    end
    return tree.Nodes[id]
end

function Tree.advance(tree: Tree, nodeId: string, optionIndex: number): (Node?, string?)
    local node = Tree.nodeOf(tree, nodeId)
    if not node then
        return nil, "unknown node"
    end
    if type(optionIndex) ~= "number" or optionIndex ~= math.floor(optionIndex) then
        return nil, "invalid choice"
    end
    local choice = node.Choices[optionIndex]
    if not choice then
        return nil, "invalid choice"
    end
    if type(choice.NextId) ~= "string" or choice.NextId == "" then
        return nil, nil
    end
    local nextNode = Tree.nodeOf(tree, choice.NextId)
    if not nextNode then
        return nil, "missing target"
    end
    return nextNode, nil
end

return Tree
