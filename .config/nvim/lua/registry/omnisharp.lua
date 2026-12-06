-- The official registry entry points at v2.0.0 but still asks for the -net6.0
-- asset names, which v2 no longer ships, so the download 404s. This is that
-- entry with the names corrected.
-- Delete this file and its line in index.lua once
-- https://github.com/mason-org/mason-registry/pull/18206 is merged.
return {
    name = "omnisharp",
    description = "OmniSharp language server based on Roslyn workspaces. Requires the .NET 10 runtime.",
    homepage = "https://github.com/OmniSharp/omnisharp-roslyn",
    licenses = { "MIT" },
    languages = { "C#" },
    categories = { "LSP" },
    source = {
        id = "pkg:github/OmniSharp/omnisharp-roslyn@v2.0.0",
        asset = {
            { target = "darwin_x64", file = "omnisharp-osx-x64.zip:libexec/" },
            { target = "darwin_arm64", file = "omnisharp-osx-arm64.zip:libexec/" },
            { target = "linux_x64", file = "omnisharp-linux-x64.zip:libexec/" },
            { target = "linux_arm64", file = "omnisharp-linux-arm64.zip:libexec/" },
            { target = "win_x64", file = "omnisharp-win-x64.zip:libexec/" },
            { target = "win_arm64", file = "omnisharp-win-arm64.zip:libexec/" },
        },
    },
    schemas = {
        lsp = "vscode:https://raw.githubusercontent.com/OmniSharp/omnisharp-vscode/master/package.json",
    },
    bin = {
        OmniSharp = "dotnet:libexec/OmniSharp.dll",
    },
    neovim = {
        lspconfig = "omnisharp",
    },
}
