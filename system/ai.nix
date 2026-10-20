# Local AI: ollama runs the models on the RTX 3050, Open WebUI is the chat
# frontend at http://localhost:8080 (this machine only).
{ pkgs, ... }:

{
  # Local LLMs on the 3050. CUDA workloads use the dGPU directly, no wrapper needed.
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    # Kept downloaded. 4B fits in the 3050's 4 GB of VRAM.
    loadModels = [ "qwen3:4b" ];
  };

  services.open-webui = {
    enable = true;
    host = "127.0.0.1";
    port = 8080;
    environment = {
      OLLAMA_BASE_URL = "http://127.0.0.1:11434";
      DEFAULT_MODELS = "qwen3:4b";
      # Single user on this machine only, so no login screen
      WEBUI_AUTH = "False";
      # Web search through DuckDuckGo (no API key). The toggle is under the
      # "+" in the chat box. These only apply on first start; after that it's
      # Admin Panel -> Settings -> Web Search.
      ENABLE_WEB_SEARCH = "True";
      WEB_SEARCH_ENGINE = "duckduckgo";
      # Only local models, no telemetry
      ENABLE_OPENAI_API = "False";
      ANONYMIZED_TELEMETRY = "False";
      DO_NOT_TRACK = "True";
      SCARF_NO_ANALYTICS = "True";
    };
  };
}
