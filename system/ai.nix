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
      # Web search through DuckDuckGo (no API key). The toggle is under the
      # "+" in the chat box.
      ENABLE_WEB_SEARCH = "True";
      WEB_SEARCH_ENGINE = "duckduckgo";
      # No built-in tools (memory, notes, terminals, …): their descriptions were
      # sent with every message, ~6000 tokens, more than the model's whole 4096
      # context, so even "hi" failed. Web search still works, the classic way:
      # Open WebUI searches and adds the relevant bits to your message.
      DEFAULT_MODEL_METADATA = builtins.toJSON { capabilities.builtin_tools = false; };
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
