# lifefetch flake

Standalone Nix flake that builds [lifefetch](https://github.com/bhanuprassad/lifefetch) straight from GitHub.

```sh
nix run "github:nebunebu/lifefetch"                       # run
nix run "github:nebunebu/lifefetch" -- -C -x 32k          # local LLM fit at 32k context
```
