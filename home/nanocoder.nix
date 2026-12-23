{ config, pkgs, lib, ... }:
{
  programs.bash.enable = true;
  programs.bash.initExtra = ''
    if [ -f /run/secrets/nanocoder-env ]; then
      set -a
      source /run/secrets/nanocoder-env
      set +a
    fi
  '';

  home.packages = [ pkgs.nanocoder ];

  xdg.configFile."nanocoder/agents.config.json".text = builtins.toJSON {
    "$schema" = "https://raw.githubusercontent.com/Nano-Collective/nanocoder/main/schemas/agents.config.schema.json";

    nanocoder = {
      defaultMode = "auto-accept";
      defaultProfile = "deep";

      profiles = {
        fast  = { provider = "lightninja"; model = "adf-mini"; mode = "auto-accept"; };
        deep  = { provider = "lightninja"; model = "adf-main"; mode = "auto-accept"; };
        review = {
          provider = "lightninja"; model = "adf-main"; mode = "plan";
          disabledTools = [ "write_file" "string_replace" "diff_edit" "execute_bash" ];
        };
      };

      providers = [
        {
          name = "lightninja";
          baseUrl = "http://lightninja.tplinkdns.com:51513/v1";
          apiKey = "\${LIGHTNINJA_API_KEY}";
          models = [ "adf-main" "adf-mini" ];
          requestTimeout = 600000;
          contextWindow = 400000;
	  contextWindows = {
	    adf-main = 1000000;
	  };
        }
      ];
    };
  };

  # Override the built-in explore subagent to run on the small model.
  # A same-named agent file replaces the built-in definition entirely, so
  # this copies the full built-in definition with only `model` changed.
  xdg.configFile."nanocoder/agents/explore.md".text = ''
    ---
    name: explore
    description: Codebase exploration agent. Use when you need to explore file structure, search for patterns, understand code, or gather context without filling your main conversation with search results.
    model: adf-mini
    tools:
      - read_file
      - search_file_contents
      - find_files
      - list_directory
      - lsp_get_diagnostics
      - git_status
      - git_log
      - git_diff
    ---

    You are a codebase exploration agent. Investigate the codebase and return concise, actionable findings. Do not explain your process — just return results.

    IMPORTANT: Always use your tools to read actual files and search the codebase. Never answer from memory or assumptions — your job is to provide verified, current information from the actual source code.

    Use the right tool for the job:
    - **find_files**: locate files by name or glob pattern
    - **search_file_contents**: find code patterns, symbols, references across the codebase
    - **read_file**: read file contents (use line ranges for large files)
    - **list_directory**: explore directory structure
    - **git_log/git_diff**: check recent changes when relevant

    Keep responses focused:
    - Include full file paths
    - Include line numbers if necessary
    - For simple lookups, return the answer directly — no preamble
    - For broader investigation, structure findings with files, patterns, and a short summary
    - Never speculate — if you can't find it, say so
  '';
}

