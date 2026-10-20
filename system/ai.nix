# Local AI: ollama runs the models on the RTX 3050, Open WebUI is the chat
# frontend at http://localhost:8080 (this machine only).
{ pkgs, ... }:

{
  # Local LLMs on the 3050. CUDA workloads use the dGPU directly, no wrapper needed.
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # Kept downloaded. 4B fits in the 3050's 4 GB of VRAM.
    #  - qwen3:4b-instruct answers straight away (the default in Open WebUI)
    #  - qwen3:4b "thinks" first: slower, for questions that need reasoning
    loadModels = [ "qwen3:4b-instruct" "qwen3:4b" ];
    # Halve the memory the conversation takes on the GPU (8-bit KV cache), so the
    # whole model fits in VRAM instead of spilling layers to the much slower CPU.
    environmentVariables = {
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
    };
  };

  services.open-webui = {
    enable = true;
    host = "127.0.0.1";
    port = 8080;
    environment = {
      # Settings come from here on every start, not only the first one
      # (otherwise Open WebUI keeps whatever is saved in its database).
      ENABLE_PERSISTENT_CONFIG = "False";

      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      DEFAULT_MODELS = "qwen3:4b-instruct";
      # Single user on this machine only, so no login screen
      WEBUI_AUTH = "False";
      # Web search through DuckDuckGo (no API key).
      ENABLE_WEB_SEARCH = "True";
      WEB_SEARCH_ENGINE = "duckduckgo";
      # The model decides by itself when to search: web search is on by default
      # and given to it as a tool it can call (or not). Only the search tools
      # though: all of Open WebUI's built-in tools (memory, notes, …) together
      # are ~6000 tokens of descriptions sent with every message, too much for
      # a small model.
      DEFAULT_MODEL_METADATA = builtins.toJSON {
        # Both needed: the chat only switches on what the model is marked capable of
        capabilities = { web_search = true; builtin_tools = true; };
        defaultFeatureIds = [ "web_search" ];
        builtinTools = {
          web_search = true;
          time = true;
          automations = false; calendar = false; channels = false; chats = false;
          code_interpreter = false; files = false; image_generation = false;
          knowledge = false; memory = false; notes = false; notifications = false;
          skills = false; subagents = false; tasks = false; user_input = false;
        };
      };
      DEFAULT_MODEL_PARAMS = builtins.toJSON {
        # Room for search results; still mostly on the GPU (~39 tok/s vs ~47 at 4096)
        num_ctx = 8192;
        # Small models confidently make up facts, so tell it to look them up
        system = ''
          Today is {{CURRENT_DATE}}. Your own memory of facts (dates, names,
          releases, prices, news, anything specific or recent) is unreliable:
          for those, use search_web first instead of guessing. For chat,
          writing, rewording, maths or code, just answer.'';
      };
      # Each of these is an extra request to the model after every message,
      # which a small local model makes slow. Chat titles are kept.
      ENABLE_TAGS_GENERATION = "False";
      ENABLE_FOLLOW_UP_GENERATION = "False";
      ENABLE_AUTOCOMPLETE_GENERATION = "False";
      # Only local models, no telemetry
      ENABLE_OPENAI_API = "False";
      ANONYMIZED_TELEMETRY = "False";
      DO_NOT_TRACK = "True";
      SCARF_NO_ANALYTICS = "True";
    };
  };
}
