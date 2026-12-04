{
  programs.fish = {
    enable = true;
    shellAliases = {
      nv = "nvim --server ~/.cache/nvim/server.pipe";
      vi = "nvim";
      timer = "~/bin/timer";
      pp = "~/scripts/wp";
      cat = "bat";
      rpi = "ssh -t fe3o4@172.20.10.14 'tmux attach 2>/dev/null || tmux new -s main'";
      nvim-dev =
        "VIMRUNTIME=/home/n451/Clone/neovim/runtime "
        + "/home/n451/Clone/neovim/build/bin/nvim --luamod-dev";
    };
    interactiveShellInit = ''
      set -g fish_greeting
    '';
    shellInit = ''
      set -gx BROWSER wsl-open
      set -gx NODE_USE_ENV_PROXY 1
      fish_add_path "/home/n451/.local/bin"
      fish_add_path ~/.npm-global/bin
      if test -f ~/.config/private-env
        source ~/.config/private-env
      end
      fish_add_path ~/bin/
      if test -f ~/secret/AI.fish
          source ~/secret/AI.fish
      end
      if test -f ~/secret/SPOTIFY.fish
          source ~/secret/SPOTIFY.fish
          set -q SPOTIFY_CLIENT_ID; and set -gx SPOTIFY_CLIENT_ID $SPOTIFY_CLIENT_ID
          set -q SPOTIFY_CLIENT_SECRET; and set -gx SPOTIFY_CLIENT_SECRET $SPOTIFY_CLIENT_SECRET
      end

      if test -f ~/secret/OPENAI.fish
        source ~/secret/OPENAI.fish
      end
      set LEDGER_FILE ~/Documents/Notes/ledger.md

      function print_osc7 --on-event fish_prompt
        printf '\e]7;file://%s\e\\' "$PWD"
        printf '\e]133;A\a'
      end

      zoxide init fish | source
    '';
    shellAbbrs = {
      rack = "cd Binaries/Rack2Pro/ ; steam-run ./Rack";
      # Flake updates modify user-owned files and must keep the user's VPN
      # proxy and GitHub credentials, both of which sudo normally strips.
      nfu = "cd ~/nixos-config; and nix flake update";
      nrs = "~/scripts/rebuild-os";
      gd = "git diff --output-indicator-new=' ' --output-indicator-old=' '";
      em = "emacs -nw";
      cd = "z";
      lg = "lazygit";
      ls = "eza -lah";
    };
  };
}
