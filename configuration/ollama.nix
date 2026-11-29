# Local LLM server. `acceleration` selects the nixpkgs build: "cpu" (default),
# "rocm" (AMD), "cuda" (NVIDIA) or "vulkan".
{ acceleration ? "cpu" }:
{ pkgs, ... }:
{
  services.ollama = {
    enable = true;
    package = pkgs."ollama-${acceleration}";
    host = "127.0.0.1";
    openFirewall = false;
  };
}
