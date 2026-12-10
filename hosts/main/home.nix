{
  pkgs,
  gnomeExtensions,
  ...
}:
let
  light_wp = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/LPbigFish/nixos/refs/heads/main/.github/images/image_uw.jpg";
    sha256 = "0n20194xkwhlbizyva43698q0mmgdpdwrgrv3hmi7zbmx0lskrwc";
  };
  dark_wp = builtins.fetchurl {
    url = "https://raw.githubusercontent.com/LPbigFish/nixos/refs/heads/main/.github/images/image_dark_uw.jpg";
    sha256 = "0y3wcdp954j3kc0wxg56mc5kmi5h8xpw1pv7vrq9qb60khw22h1m";
  };
  # ponytail: union gstack derivation skills + hand-written skills into one tree.
  opencodeSkills = pkgs.runCommand "opencode-skills" { } ''
    mkdir $out
    cp -r ${pkgs.gstack}/skills/. $out/
    cp -r ${../../files/opencode/skills}/. $out/
  '';
in
{

  imports = [
    ./dconf.nix
  ];

  home.username = "lpbigfish";
  home.homeDirectory = "/home/lpbigfish";
  home.enableNixpkgsReleaseCheck = false;
  home.stateVersion = "25.05";

  home.packages =
    (with pkgs; [
      (discord.override {
        #        withOpenASAR = true;
        withVencord = true;
      })
      zsh-powerlevel10k
      gnome-tweaks
      libreoffice-qt
      hunspell
      hunspellDicts.cs_CZ
      hunspellDicts.en_US
      #davinci-resolve
      resolve-convert
      pavucontrol
      #audacity
      qbittorrent
      monero-gui
      tidal-hifi
      qdirstat
      obsidian
      opencode
      postman
      android-studio
      android-studio-tools
      codex
      (vivaldi.override {
        proprietaryCodecs = true;
        enableWidevine = true;
      })
      gimp
      beeper
      flowsurface
    ])
    ++ (with pkgs.jetbrains; [
      idea
    ])
    ++ gnomeExtensions.extensions;

  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus";
      package = pkgs.papirus-icon-theme;
    };
    gtk4.theme = null;
    theme = {
      name = "Orchis";
      package = pkgs.orchis-theme.override {
        tweaks = [
          "black"
          "primary"
          "compact"
          "dock"
        ];
      };
    };
  };

  programs = {
    codex = {
      enable = true;
      skills = opencodeSkills;
      #      settings.mcp_servers = {
      #        nixos = {
      #          command = "nix";
      #          args = [
      #            "run"
      #            "github:utensils/mcp-nixos"
      #            "--"
      #          ];
      #        };
      #        zai-mcp-server = {
      #          command = "npx";
      #          args = [
      #            "-y"
      #            "@z_ai/mcp-server"
      #          ];
      #          env_vars = [
      #            "Z_AI_API_KEY"
      #            "Z_AI_MODE"
      #          ];
      #        };
      #        web-search-prime = {
      #          url = "https://api.z.ai/api/mcp/web_search_prime/mcp";
      #          bearer_token_env_var = "Z_AI_API_KEY";
      #        };
      #        web-reader = {
      #          url = "https://api.z.ai/api/mcp/web_reader/mcp";
      #          bearer_token_env_var = "Z_AI_API_KEY";
      #        };
      #        zread = {
      #          url = "https://api.z.ai/api/mcp/zread/mcp";
      #          bearer_token_env_var = "Z_AI_API_KEY";
      #        };
      #      };
    };
    vicinae = {
      enable = true;

      systemd = {
        enable = true; # default: false
        autoStart = true; # default: false
      };
      extensions = [
        (pkgs.mkRayCastExtension {
          name = "google-search";
          rev = "62edb5f5b52d28d38c918add66553e827d9cdc4b";
          hash = "sha256-L1uXvVu640AIm+FUMYKxZ0mnvwpA6cAdJpOPBvnbtuk=";
          # ponytail: vicinae LocalStorage.getItem returns null, ext guards only undefined -> crash on empty history
          postBuild = ''
            sed -i 's/===void 0?\[\]:JSON.parse/==null?[]:JSON.parse/g' "$HOME/.config/raycast/extensions/"*/*.js
          '';
        })
      ];
      settings = {
        providers.calculator.preferences.backend = "qalculate";
        theme.dark.name = "one-dark";
        launcher_window = {
          opacity = 0.8;
        };
      };
    };
    vscode = {
      enable = true;
      package = pkgs.vscode;
    };
    zed-editor = {
      enable = true;
      extensions = [
        "nix"
        "elixir"
        "haskell"
      ];
    };
    eza = {
      enable = true;
      enableZshIntegration = true;
    };
    gnome-shell = {
      enable = true;
    };
    git = {
      enable = true;
      settings.user = {
        email = "lpbyblock@gmail.com";
        name = "LPbigFish";
      };
    };
    obs-studio = {
      enable = true;

      package = (
        pkgs.obs-studio.override {
          cudaSupport = true;
        }
      );

      plugins = with pkgs.obs-studio-plugins; [
        wlrobs
        obs-backgroundremoval
        obs-pipewire-audio-capture
        obs-gstreamer
        obs-vkcapture
      ];
    };
    zsh = {
      enable = true;
      syntaxHighlighting.enable = true;
      autosuggestion.enable = true;
      shellAliases = {
        ls = "eza";
      };
      initContent = ''
        [[ -r /run/secrets/z-ai-env ]] && { set -a; source /run/secrets/z-ai-env; set +a; }
        source ${pkgs.zsh-powerlevel10k}/share/zsh-powerlevel10k/powerlevel10k.zsh-theme
          [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

          # General
          POWERLEVEL9K_BACKGROUND='#F7F7F7'
          POWERLEVEL9K_FOREGROUND='#1C1C1C'

          # OS logo
          POWERLEVEL9K_OS_ICON_BACKGROUND='#FFFFFF'
          POWERLEVEL9K_OS_ICON_FOREGROUND='#1C1C1C'

          # Directory
          POWERLEVEL9K_DIR_BACKGROUND='#FFFFFF'
          POWERLEVEL9K_DIR_FOREGROUND='#1C1C1C'
          POWERLEVEL9K_DIR_ANCHOR_FOREGROUND='#1C1C1C'

          # VCS (git)
          POWERLEVEL9K_VCS_CLEAN_BACKGROUND='#E8E8E8'
          POWERLEVEL9K_VCS_CLEAN_FOREGROUND='#1C1C1C'
          POWERLEVEL9K_VCS_UNTRACKED_BACKGROUND='#E8E8E8'
          POWERLEVEL9K_VCS_UNTRACKED_FOREGROUND='#7F7F7F'
          POWERLEVEL9K_VCS_MODIFIED_BACKGROUND='#E8E8E8'
          POWERLEVEL9K_VCS_MODIFIED_FOREGROUND='#7F7F7F'

          # Status segment
          POWERLEVEL9K_STATUS_OK_BACKGROUND='#FFFFFF'
          POWERLEVEL9K_STATUS_OK_FOREGROUND='#7F7F7F'
      '';
    };
    alacritty = {
      enable = true;
      theme = "one_dark";
      settings = {
        keyboard.bindings = [
          {
            key = "N";
            mods = "Control|Shift";
            action = "CreateNewWindow";
          }
        ];
        window = {
          opacity = 0.9;
        };
        font = {
          size = 9;
        };
      };
    };
  };

  dconf = {
    enable = true;
    settings = {
      "org/gnome/shell" = {
        disable-user-extensions = false;
        enabled-extensions = gnomeExtensions.extensionUuidList;
      };

      "org/gnome/desktop/interface".color-scheme = "prefer-dark";
      "org/gnome/desktop/background" = {
        picture-uri = "file://${light_wp}";
        picture-uri-dark = "file://${dark_wp}";
      };
    };
  };

  home.file = {
    ".p10k.zsh".source = ../../modules/.p10k.zsh;
    ".config/opencode/skills".source = opencodeSkills;
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    SOPS_EDITOR = "nvim";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
