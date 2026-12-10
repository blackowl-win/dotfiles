{ config, pkgs, user, ... }:

let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
in

{
  home.username = user;
  home.homeDirectory = "/Users/${user}";
  home.stateVersion = "24.11";
  home.packages = with pkgs; [
    # cli i use constantly
    ripgrep   # fast search
    fd        # fast find
    fzf       # fuzzy finder
    jq        # json on the command line
    yq-go
    gnumake
    lazygit
    neovim
    nodejs_24
    (yarn.override { nodejs = nodejs_24; })
    kubectx
    uv
    go
    golangci-lint
    #graphify
    # the font everything renders in
    nerd-fonts.hack
    mongosh

    #github actions
    act
    actionlint
    zizmor
    shellcheck
    yamllint
    gh

    #Infrastructure
    opentofu
    awscli2
    kubectl
    kubernetes-helm
    kind
    fluxcd
  ];
  fonts.fontconfig.enable = true;
  home.sessionVariables.EDITOR = "nvim";

  programs.zsh = {
    enable = true;
    autosuggestion.enable = true;      # ghost text from history
    syntaxHighlighting.enable = true;  # commands turn green when valid
     
    initContent = ''
    # NVM initialization
    export NVM_DIR="$HOME/.nvm"

    if [[ -s /opt/homebrew/opt/nvm/nvm.sh ]]; then
      source /opt/homebrew/opt/nvm/nvm.sh
    elif [[ -s "$NVM_DIR/nvm.sh" ]]; then
      source "$NVM_DIR/nvm.sh"
    fi

    # Activate default Node.js
    if command -v nvm >/dev/null 2>&1; then
      nvm use default --silent
    fi

    # Ensure NVM Node.js takes priority over Nix/Homebrew
    if [[ -n "$NVM_BIN" && -d "$NVM_BIN" ]]; then
      path=("$NVM_BIN" ''${path:#$NVM_BIN})
      typeset -U path
    fi

    # Go binaries
    if command -v go >/dev/null 2>&1; then
      export PATH="$PATH:$(go env GOPATH)/bin"
    fi

    bindkey '^f' autosuggest-accept
  '';

    shellAliases = {
      ".." = "cd ..";
      add = "git add .";
      push = "git push";
      pull = "git pull";
      m = "git switch main";
      mt = "git switch master";
      cc = "claude --dangerously-skip-permissions";
      co = "codex -- --full-auto";
      k = "kubectl";
      kx = "kubectx";
      kn = "kubens";
      kgp = "kubectl get pods";
      kgn = "kubectl get nodes";
      fc = "flux check";
      fks = "flux get ks -A";
      fhr = "flux get hr -A";
      fsa = "flux get source all -A";
      gp = "git pull";
      gpu = "git push -u origin";
      gcb = "git checkout -b";
      gcm = "git checkout master";
      fm = "pnpm turbo format";
      li = "pnpm turbo lint";
      ft = "pnpm feature";
      st = "git status";
      gco = "git commit -m";
    };
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$cmd_duration$line_break$character";
      character = {
        success_symbol = "[❯](purple)";
        error_symbol = "[❯](red)";
      };
      cmd_duration.format = "[$duration]($style) ";
    };
  };

  # Edit-in-place: the real file stays in my repo, ~/.config just points at it.
  home.file.".config/wezterm".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm";
  home.file.".config/nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/nvim";
  home.file.".config/herdr".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/herdr";
  home.file.".claude/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.claude/settings.json";

  # Keep Pi's credential and runtime state local by linking only authored files and directories.
  home.file.".pi/agent/themes".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/themes";
  home.file.".pi/agent/extensions".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/extensions";
  home.file.".pi/agent/models.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/models.json";
  home.file.".pi/agent/settings.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.pi/agent/settings.json";

  home.file.".claude/CLAUDE.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".codex/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
  home.file.".config/opencode/AGENTS.md".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/AGENTS.md";
}
