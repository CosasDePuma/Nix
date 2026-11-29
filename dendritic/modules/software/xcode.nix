{lib, ...}: {
  flake.darwinModules.software-xcode = {
    homebrew.masApps."xcode" = lib.mkDefault 497799835;
  };
}
