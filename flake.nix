{
  description = "Instrument-focus devshell — download toolchain (moved from global HM packages 2026-12-12)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs = { self, nixpkgs }: let
    forAllSystems = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ];
  in {
    devShells = forAllSystems (system: let
      pkgs = nixpkgs.legacyPackages.${system};
    in {
      default = pkgs.mkShell {
        # engine/build_song.py yt-dlp download step (YTDLP env override).
        # demucs/ffmpeg still come from the project venv / global ffmpeg.
        packages = [ pkgs.yt-dlp ];
      };
    });
  };
}
