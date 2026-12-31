defmodule PersistConfig do
  @moduledoc ~S"""
  Persists the configurations from a list of files _during compilation_.

  Also puts the current application name in a module attribute and provides
  macros `get_env/2`, `get_app_env/3`, and `get_all_env/1` for concise
  configuration value retrieval.

  See the [README](readme.html) for installation instructions and usage
  examples.
  """

  @doc """
  Persists the configurations from a list of files _during compilation_.

  Also puts the current application name in a module attribute.

  `use PersistConfig` supports the following options:

  - `:app` - Module attribute to hold the current application name,
    defaults to `:app` (accessed via `@app`)
  - `:files` - Wildcard paths, defaults to `["config/persist*.exs"]`

  Option `:files` selects the files whose configurations will be persisted.
  Each wildcard path is relative to the root. If no matching files are found,
  no configurations will be persisted.
  """
  defmacro __using__(options \\ []) do
    app = Keyword.get(options, :app, :app)
    files = Keyword.get(options, :files, ["config/persist*.exs"])
    files = Enum.flat_map(files, &Path.wildcard/1)

    quote bind_quoted: [app: app, files: files], unquote: true do
      import unquote(__MODULE__)

      Enum.each(files, fn file ->
        @external_resource file
        Config.Reader.read!(file) |> Application.put_all_env(persistent: true)
      end)

      Module.put_attribute(__MODULE__, app, Mix.Project.config()[:app])
    end
  end

  @doc """
  Returns the value for `key` in the current application's environment.

  If the configuration parameter does not exist, returns the `default` value.
  """
  @doc since: "0.4.0"
  defmacro get_env(key, default \\ nil) do
    app = Mix.Project.config()[:app]

    quote bind_quoted: [app: app, key: key, default: default] do
      :application.get_env(app, key, default)
    end
  end

  @doc """
  Returns the value for `key` in the given `app`'s environment.

  If the configuration parameter does not exist, returns the `default` value.
  """
  @doc since: "0.4.24"
  defmacro get_app_env(app, key, default \\ nil) do
    quote bind_quoted: [app: app, key: key, default: default] do
      :application.get_env(app, key, default)
    end
  end

  @doc """
  Returns all key-value pairs for `app`.
  """
  @doc since: "0.4.27"
  defmacro get_all_env(app) do
    quote bind_quoted: [app: app] do
      :application.get_all_env(app)
    end
  end
end
