{
  pkgs ? import <nixpkgs> { },
}:
pkgs.mkShell {
  packages = with pkgs; [
    typescript-language-server
    typescript
    tailwindcss-language-server
    bun
    nodejs
    svelte-check
    svelte-language-server
    (yarn.override { inherit nodejs; })
    biome
  ];
}
