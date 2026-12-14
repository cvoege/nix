{ config, pkgs, ... }:

let
  isDarwin = pkgs.stdenv.isDarwin;
  # successPromptChar = if isDarwin then "ᛗ" else "ᛥ";
  successPromptChar = "👌";
  errorPromptChar = "👀";


  workEmail = "colton@getaleph.com";
  githubEmail = "6777709+cvoege@users.noreply.github.com";
  firstName = "Colton";
  lastName = "Voege";
  nameHint = "V as in Victor";
  homePath = builtins.getEnv "HOME";
  username = builtins.getEnv "USER";

  # herdr (https://herdr.dev) isn't in nixpkgs and this config doesn't use
  # flakes, so it's not installable via the nix method on their install page
  # (`nix run github:herdrdev/herdr/...`). Instead we grab the prebuilt
  # release binary for this platform directly, pinned by content hash like any other fetchurl.
  #
  # `name` must carry the version. A fetchurl store path is keyed by (name,
  # hash) and never the URL, so without the version both releases share the name
  # `herdr-macos-aarch64` — and bumping herdrVersion while forgetting to update
  # sha256 silently reuses the cached OLD binary instead of failing.
  herdrVersion = "0.9.5";
  herdrSources = {
    aarch64-darwin = {
      name = "herdr-${herdrVersion}-macos-aarch64";
      url = "https://github.com/herdrdev/herdr/releases/download/v${herdrVersion}/herdr-macos-aarch64";
      sha256 = "1qm7qdbh2afh7npli3m17174w5zlj91qjb1q45a07a0558iw4xzv";
    };
    x86_64-darwin = {
      name = "herdr-${herdrVersion}-macos-x86_64";
      url = "https://github.com/herdrdev/herdr/releases/download/v${herdrVersion}/herdr-macos-x86_64";
      sha256 = "0s8k3z8fmysm14yap4f3j5iw8mmdpw38nws5wbilarvzxh4akc2z";
    };
    x86_64-linux = {
      name = "herdr-${herdrVersion}-linux-x86_64";
      url = "https://github.com/herdrdev/herdr/releases/download/v${herdrVersion}/herdr-linux-x86_64";
      sha256 = "17cjb6gxh2wna8vv4bil82dz0qflfrpjcckwswc037jaifyfin8l";
    };
    aarch64-linux = {
      name = "herdr-${herdrVersion}-linux-aarch64";
      url = "https://github.com/herdrdev/herdr/releases/download/v${herdrVersion}/herdr-linux-aarch64";
      sha256 = "0z49850w8bkcvbl6zr7l6nif9j6azyfjgvw06r95j2555mpm7mqp";
    };
  };
  herdr = pkgs.runCommand "herdr-${herdrVersion}" { } ''
    mkdir -p $out/bin
    cp ${pkgs.fetchurl herdrSources.${pkgs.stdenv.hostPlatform.system}} $out/bin/herdr
    chmod +x $out/bin/herdr
  '';
in
{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = username;
  home.homeDirectory = homePath;

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')

    pkgs.python313
    pkgs.bash-completion
    pkgs.fd
    pkgs.gnugrep
    pkgs.gnused
    pkgs.gnutar
    pkgs.htop
    pkgs.jq
    pkgs.just
    pkgs.coreutils
    pkgs.difftastic
    pkgs.nix-direnv
    pkgs.nix-bash-completions
    pkgs.nix-index
    pkgs.nix-info
    pkgs.nixpkgs-fmt
    pkgs.nodejs_24
    pkgs.yarn
    pkgs.ncdu
    pkgs.gnupg
    pkgs.pnpm
    pkgs.opensshWithKerberos
    pkgs.postgresql
    pkgs.shellcheck
    pkgs.unzip
    pkgs.wget
    pkgs.which
    pkgs.zip
    pkgs.neovim
    # pkgs.codex
    # pkgs.mongodb-cli
    # pkgs.mongodb-tools
    # pkgs.ruby
    pkgs.devenv
    pkgs.go
    # pkgs.claude-code
    pkgs.opentofu
    pkgs.bun
    # Declarative CLI argument parsing for ./bin/* (see the `# @cmd` comments).
    pkgs.argc
    # pkgs.uv
    pkgs.docker-client
    pkgs.docker-compose
    herdr
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # PR-stacking utilities. Named git-* so they become `git stack` (with a
    # `git stack restack` subcommand).
    # See ./bin/*; ~/.bin is already on PATH (set in programs.bash.initExtra).
    ".bin/git-stack" = { source = ./bin/git-stack; executable = true; };
    ".bin/cw" = { source = ./bin/cw; executable = true; };
    ".bin/ct" = { source = ./bin/ct; executable = true; };
    ".bin/cnotify" = { source = ./bin/cnotify; executable = true; };

    # ".claude/agents" = { source = ./claude-home/agents; recursive = true; };
    # ".claude/commands" = { source = ./claude-home/commands; recursive = true; };
    ".claude/skills" = { source = ./claude-home/skills; recursive = true; };
    # ".claude/workflows" = { source = ./claude-home/workflows; recursive = true; };
    ".claude/settings-base.json" = { source = ./claude-home/settings-base.json; };
    ".claude/CLAUDE.md" = { source = ./agent-shared/AGENTS.md; };
    ".pi/agent/AGENTS.md" = { source = ./agent-shared/AGENTS.md; };
    ".pi/agent/settings-base.json" = { source = ./pi-home/settings-base.json; };
    ".pi/agent/skills" = { source = ./agent-nonclaude-shared/skills; recursive = true; };
    # ".pi/agent/agents" = { source = ./agent-nonclaude-shared/agents; recursive = true; };
    ".config/opencode/skills" = { source = ./agent-nonclaude-shared/skills; recursive = true; };
    # ".config/opencode/agents" = { source = ./agent-nonclaude-shared/agents; recursive = true; };
    ".config/opencode/AGENTS.md" = { source = ./agent-shared/AGENTS.md; };
    ".config/herdr/config.toml" = { source = ./herdr/config.toml; };
    ".config/ghostty/config" = { source = ./ghostty/config; };
    ".config/nvim" = { source = ./nvim/config; recursive = true; };

    ".config/zed/settings-base.json" = { source = ./zed/settings-base.json; };

    ".docker/cli-plugins/docker-compose".source = "${pkgs.docker-compose}/libexec/docker/cli-plugins/docker-compose";

    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/colton/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
      # Fuck you keith
      EDITOR = "nano";
      HISTCONTROL = "ignoreboth";
      PAGER = "less";
      LESS = "-iR";
      BASH_SILENCE_DEPRECATION_WARNING = "1";
      USE_GKE_GCLOUD_AUTH_PLUGIN = "True";
      DO_NOT_TRACK = "1";
      # Shared turbo filesystem cache so the monorepo and all cw worktrees read
      # and write one content-addressed pool instead of rebuilding per-worktree.
      TURBO_CACHE_DIR = "${config.home.homeDirectory}/.cache/turbo/monorepo";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.starship.enable = true;
  programs.starship.settings = {
    add_newline = false;
    character = rec {
      success_symbol = "[${successPromptChar}](bright-green)";
      error_symbol = "[${errorPromptChar}](bright-red)";
    };
    directory.style = "fg:#d442f5";
    nix_shell = {
      pure_msg = "";
      impure_msg = "";
      format = "via [$symbol$state]($style) ";
    };
    kubernetes = {
      disabled = true;
      style = "fg:#326ce5";
    };

    # disabled plugins
    aws.disabled = true;
    cmd_duration.disabled = true;
    gcloud.disabled = true;
    package.disabled = true;
  };

  programs.tmux = {
    enable = true;
    tmuxp.enable = true;
    historyLimit = 500000;
    shortcut = "j";
    extraConfig = ''
      # ijkl arrow key style pane selection
      bind -n M-j select-pane -L
      bind -n M-i select-pane -U
      bind -n M-k select-pane -D
      bind -n M-l select-pane -R

      # split panes using | and -
      # A window with @cw_dir set (see bin/cw) splits into that directory; every
      # other window keeps tmux's default (the session's working directory),
      # since an empty -c is the same as passing no -c at all.
      bind | split-window -h -c "#{?#{==:#{@cw_dir},},,#{@cw_dir}}"
      bind - split-window -v -c "#{?#{==:#{@cw_dir},},,#{@cw_dir}}"
      unbind '"'
      unbind %

      set-option -g mouse off
    '';
  };

  programs.bash = {
    enable = true;
    inherit (config.home) sessionVariables;

    historyFileSize = -1;
    historySize = -1;
    shellAliases = {
      ls = "ls --color=auto";
      l = "exa -alFT -L 1";
      ll = "ls -ahlFG";
      dev = "${homePath}/code/beacons/dev.sh";

      d = "docker";
      da = "docker ps -a";
      di = "docker images";
      de = "docker exec -it";
      dr = "docker run --rm -it";
      daq = "docker ps -aq";
      drma = "docker stop $(docker ps -aq) && docker rm -f $(docker ps -aq)";
      dc = "docker-compose";
      k = "kubectl";

      # PR stacking (script lives in ./bin, exposed as `git stack`)
      restack = "git stack restack";
      gstk = "git stack";
    };

    initExtra = ''
      shopt -s histappend
      set +h

      export DO_NOT_TRACK=1
      export TEMPORAL_CONFIG_FILE="$HOME/.config/temporalio/temporal.toml"

      # Re-assert nix paths ahead of macOS path_helper, which /etc/profile runs on
      # every login shell and which re-prepends /usr/bin, /bin, etc. to the front of
      # PATH — burying ~/.nix-profile/bin so `bash` resolves to the old /bin/bash 3.2.
      export PATH="$HOME/.nix-profile/bin:/etc/profiles/per-user/$USER/bin:/nix/var/nix/profiles/default/bin:$PATH"

      # add local scripts to path
      export PATH="$PATH:$HOME/.bin/:$HOME/.local/bin"

    '' + (if isDarwin then ''
      [[ -f /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
      # export PATH="/opt/homebrew/opt/ruby/bin:$PATH"
      # export GEM_HOME=/usr/local/opt/ruby/lib/ruby/gems/3.4.0
      # export GEM_PATH=/usr/local/opt/ruby/lib/ruby/gems/3.4.0
      # [[ -f /Users/$USER/.local/bin/mise ]] && eval "$(/Users/$USER/.local/bin/mise activate bash)"
      # [[ -f /Users/$USER/.local/bin/mise ]] && eval "$(/Users/$USER/.local/bin/mise activate --shims)"
      export PATH="/Users/$USER/.local/share/mise/shims:$PATH"
      [[ -d /Applications/Docker.app/Contents/Resources/bin/ ]] && export PATH="$PATH:/Applications/Docker.app/Contents/Resources/bin/"
      alias o=open
      if [[ -d /opt/homebrew/etc/bash_completion.d ]]; then
        for f in /opt/homebrew/etc/bash_completion.d/*; do
          [[ -f "$f" ]] && source "$f"
        done
      fi
      export XDG_CONFIG_HOME="$HOME/.config"
    '' else ''
      alias o=xdg-open
    '') + ''
      export NIX_HOME_PATH="$HOME/.config/home-manager"
      ehome() { zed "$NIX_HOME_PATH" ; }
      hms() { git -C "$NIX_HOME_PATH" pull --ff-only origin main && home-manager switch "$@" ; }

      codedir() { EDITOR="zed --wait" , vidir "$@"; }

      # bash completions
      source ~/.nix-profile/etc/profile.d/bash_completion.sh
      source ~/.nix-profile/share/bash-completion/completions/git

      if test -f ~/code/gcloud-cli/google-cloud-sdk/completion.bash.inc ; then
        source ~/code/gcloud-cli/google-cloud-sdk/completion.bash.inc
      fi
      if test -f ~/code/gcloud-cli/google-cloud-sdk/path.bash.inc ; then
        source ~/code/gcloud-cli/google-cloud-sdk/path.bash.inc
      fi
      if test -d ~/code/gcloud-cli/google-cloud-sdk/bin/ ; then
        export PATH="$PATH:$HOME/code/gcloud-cli/google-cloud-sdk/bin/"
      fi

      command -v kubectl > /dev/null 2>&1 && complete -F __start_kubectl k
      # command -v zed > /dev/null 2>&1 && export EDITOR="zed --wait"

      fixcursor() {
        tput cnorm
      }

      if test -f "$HOME/.certs/localhost-key.pem" ; then
        export LOCALHOST_KEY="$HOME/.certs/localhost-key.pem"
        export LOCALHOST_CERT="$HOME/.certs/localhost.pem"
      fi

      if test -d $HOME/.config/nvm ; then
        export NVM_DIR="$HOME/.config/nvm"
        # nvm.sh ends with `hash -r`, which fails loudly under the `set +h`
        # above ("bash: hash: hashing disabled"). Turn hashing back on just for
        # the load, then disable it again.
        set -h
        [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
        [ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion
        set +h
      fi

      git_main_branch() {
        git branch -r | grep 'HEAD' | sed 's@.*-> origin/@@'
      }

      # ex:
      #   gu - commits with message guh
      #   gu a message here - commits with message "a message here"
      gu() {
        MSG="guh"
        if [ $# -gt 0 ] ; then
          MSG="$@"
        fi
        git add -A
        git commit -m "$MSG"
      }

      # ex:
      #   guh - commits and pushes with message guh
      #   guh a message here - commits and pushes with message "a message here"
      guh() {
        MSG="guh"
        if [ $# -gt 0 ] ; then
          MSG="$@"
        fi
        git add -A
        git commit -m "$MSG"
        git put
      }

      r() {
        local pkg="$1"
        local script="$2"
        if [ "$pkg" = "gcu" ] ; then
          pkg="global-common-utils"
        elif [ "$pkg" = "ac" ] ; then
          pkg="addin-core"
        elif [ "$pkg" = "fcu" ] ; then
          pkg="frontend-common-utils"
        elif [ "$pkg" = "fcc" ] ; then
          pkg="frontend-common-components"
        elif [ "$pkg" = "uc" ] ; then
          pkg="ui-components"
        elif [ "$pkg" = "ea" ] ; then
          pkg="excel-addin"
        elif [ "$pkg" = "ga" ] ; then
          pkg="gs-addin"
        elif [ "$pkg" = "was" ] ; then
          pkg="workbook-automation-service"
        fi

        shift 2
        pnpm turbo run --filter "@getaleph/$pkg" "$script" "$@"
      }
      rp() {
        local pkg="$1"
        local script="$2"
        shift 2
        pnpm run --filter "@getaleph/$pkg" "$script" "$@"
      }

      rename-diff() {
        git diff -M20 --color-moved=dimmed-zebra --color-moved-ws=ignore-all-space $@
      }

      gwrma() {
        local repo_root worktree
        repo_root="$(git rev-parse --show-toplevel)" || return 1
        worktree_root="$(realpath "$repo_root/../$(basename "$repo_root")-worktrees")"
        for worktree in $(git worktree list | awk '{print $1}' | grep "$worktree_root") ; do git worktree remove "$worktree" ; done
      }

      start_llama() {
        llama-server   --models-dir ~/models   --no-models-autoload   --jinja   --host 127.0.0.1   --port 8080   -ngl 999
      }

      setup_meridian() {
        npm install -g @rynfar/meridian
        # claude login
        meridian setup
      }
      start_meridian() {
        meridian
      }

      copencode() {
        ANTHROPIC_API_KEY=x ANTHROPIC_BASE_URL=http://127.0.0.1:3456 opencode "$@"
      }
    '';
  };

  programs.htop.enable = true;
  programs.dircolors.enable = true;

  programs.git = {
    enable = true;
    package = pkgs.gitFull;

    lfs = {
      enable = true;
    };
    settings = {
      user.name = "${firstName} ${lastName}";
      user.email = githubEmail;
      alias = {
        co = "checkout";
        dad = "add";
        cam = "commit -am";
        ca = "commit -a";
        cm = "commit -m";
        st = "status";
        br = "branch -v";
        ff = "merge --ff-only";
        branch-name = "!git rev-parse --abbrev-ref HEAD";
        # Push current branch
        put = "!git push -u origin $(git branch-name)";
        # Pull without merging
        get = "!git pull origin $(git branch-name)";
        # Force pull: discard local commits and changes, match the remote branch
        getf = "!git fetch origin $(git branch-name) && git reset --hard FETCH_HEAD";
        # Pull Master without switching branches
        got =
          "!f() { git fetch origin $1:$1 ; }; f";
        lol = "log --graph --decorate --pretty=oneline --abbrev-commit";
        lola = "log --graph --decorate --pretty=oneline --abbrev-commit --all";

        # delete local branch and pull from remote
        fetchout =
          "!f() { git fetch origin $1 --force && git branch -f $1 origin/$1 ; }; f";
        pufl = "!git push -u origin $(git branch-name) --force-with-lease";
        shake = "remote prune origin";

        dft = "-c diff.external=difft diff";
        dlog = "-c diff.external=difft log --ext-diff -p";
        dshow = "-c diff.external=difft show --ext-diff";
      };

      diff = {
        colorMoved = "dimmed-zebra";
        colorMovedWS = "allow-indentation-change";
      };

      color.ui = true;
      push.default = "simple";
      pull.ff = "only";
      init = {
        defaultBranch = "main";
      };
      advice.addEmptyPathspec = false;
      core = {
        # editor = "zed --wait";
        ignoreCase = false;
        sshCommand = "${pkgs.opensshWithKerberos}/bin/ssh";
      };
    };
  };
}
