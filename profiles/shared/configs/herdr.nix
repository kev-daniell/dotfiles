{ lib, pkgs, ... }:

# herdr itself is managed by homebrew
let
  agentPicker = pkgs.writeShellApplication {
    name = "herdr-agent-picker";
    runtimeInputs = with pkgs; [ fzf jq ];
    text = builtins.readFile ./herdr/agent-picker.sh;
  };

  herdrConfig = {
    onboarding = false;

    theme = {
      name = "catppuccin";
      auto_switch = false;
    };

    ui = {
      status_indicators = "symbols";
      # open new tabs immediately, like tmux `prefix c`
      prompt_new_tab_name = false;
      toast.delivery = "system";
      sound.enabled = false;
    };

    # tmux-style bindings, mirrored from tmux.nix and the tmux defaults
    keys = {
      prefix = "ctrl+b";

      split_horizontal = "prefix+\"";
      split_vertical = "prefix+%";

      focus_pane_left = "ctrl+h";
      focus_pane_down = "ctrl+j";
      focus_pane_up = "ctrl+k";
      focus_pane_right = "ctrl+l";

      resize_pane_left = "prefix+shift+h";
      resize_pane_down = "prefix+shift+j";
      resize_pane_up = "prefix+shift+k";
      resize_pane_right = "prefix+shift+l";

      reload_config = "prefix+r";
      detach = "prefix+d";
      rename_tab = "prefix+comma";
      close_tab = "prefix+ampersand";
      workspace_picker = "prefix+s";
      rename_workspace = "prefix+$";
      previous_workspace = "prefix+(";
      next_workspace = "prefix+)";
      cycle_pane_next = "prefix+o";
      last_pane = "prefix+;";
      edit_scrollback = "prefix+[";

      # herdr defaults moved off keys that tmux uses
      resize_mode = "prefix+shift+r";
      settings = "prefix+shift+s";
      open_notification_target = "prefix+shift+o";

      # workspace picker: j/k move between workspaces, h/l between panes
      navigate_workspace_down = "j";
      navigate_workspace_up = "k";
      navigate_pane_down = "shift+j";
      navigate_pane_up = "shift+k";

      # herdr has no built-in agent picker
      command = [
        {
          key = "prefix+a";
          type = "popup";
          command = lib.getExe agentPicker;
          width = "70%";
          height = "60%";
        }
      ];
    };
  };
in
{
  xdg.configFile."herdr/config.toml".source =
    (pkgs.formats.toml { }).generate "herdr-config.toml" herdrConfig;
}
