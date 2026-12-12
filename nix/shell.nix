{
  nixpkgs,
  nixpkgs-unstable,
}:
nixpkgs.mkShell {
  name = "rong";
  # Get dependencies from the main package
  inputsFrom = [ (nixpkgs.callPackage ./package.nix { }) ];
  # Additional tooling
  buildInputs = builtins.attrValues {
    inherit (nixpkgs)
      go
      gopls
      golangci-lint
      gotestsum
      go-enum
      just
      just-lsp
      bun
      prettier
      nixfmt
      ;
    inherit (nixpkgs-unstable) tack;
  };
}
