{ ... }:

{
  programs.direnv = {
    enable = true;
    config = {
      global.hide_env_diff = true;
      global.warn_timeout = 0;
    };
    nix-direnv.enable = true;
    enableZshIntegration = true;
    stdlib = ''
      layout_poetry() {
        if [[ ! -f pyproject.toml ]]; then
          log_error 'No pyproject.toml found.'
          exit 2
        fi

        local VENV=$(dirname $(poetry run which python))
        export VIRTUAL_ENV=$(echo "$VENV" | rev | cut -d'/' -f2- | rev)
        export POETRY_ACTIVE=1
        PATH_add "$VENV"
      }

      layout_hatch() {
        if [[ ! -f pyproject.toml ]]; then
          log_error 'No pyproject.toml found.'
          exit 2
        fi

        HATCH_ENV=''${HATCH_ENV_ACTIVE:-default}
        # We need this to error out if the env doesn't exist in the pyproject.toml file.
        VIRTUAL_ENV=$(hatch env find $HATCH_ENV)

        if [[ ! -d $VIRTUAL_ENV ]]; then
          log_status "No virtual environment exists. Executing \`hatch env create\` to create one."
          hatch env create $HATCH_ENV
        else
          # Sync the virtual env
          hatch run true
        fi


        PATH_add "$VIRTUAL_ENV/bin"
        export HATCH_ENV_ACTIVE=$HATCH_ENV  # or VENV_ACTIVE=1
        export VIRTUAL_ENV
      }

      layout_uv() {
        if [[ ! -f pyproject.toml ]]; then
          log_error 'No pyproject.toml found.'
          exit 2
        fi

        uv sync
        VIRTUAL_ENV=$(pwd)/.venv

        PATH_add "$VIRTUAL_ENV/bin"
        export VIRTUAL_ENV
      }
    '';
  };
}
