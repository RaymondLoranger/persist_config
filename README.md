# PersistConfig

Persists the configurations from a list of files _during compilation_.

Also puts the current application name in a module attribute and provides
macros `get_env/2`, `get_app_env/3` and `get_all_env/1` for concise
configuration value retrieval.

## Installation

Add `persist_config` to your list of dependencies in `mix.exs`. Also include
the required configuration files in the `package` definition of `mix.exs`:

```elixir
def project do
  [
    app: :your_app,
    ...
    deps: deps(),
    package: package(),
    ...
  ]
end
...
def deps do
  [
    {:persist_config, "~> 0.4", runtime: false}
  ]
end
...
defp package do
  [
    # NOTE: Config files...               ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓
    files: ["lib", "mix.exs", "README*", "config/persist*.exs"],
    maintainers: [...],
    licenses: [...],
    links: %{...}
  ]
end
```

## Usage

`use PersistConfig` supports the following options:

- `:app` - module attribute to hold the current application name,
  defaults to `:app` (accessed via `@app`)
- `:files` - wildcard paths, defaults to `["config/persist*.exs"]`

Option `:files` selects the files whose configurations will be persisted.
Each wildcard path is relative to the root. If no matching files are found,
no configurations will be persisted.

Though not required, you can still import the configurations from the above
matching files in `config/config.exs` or friends. For example:

```elixir
import Config

import_config "persist_this_config.exs"
```

Even when your project is used as a dependency, this package will load and
persist the configurations from the specified files _during compilation_.

For example, you may configure some path to read an external file and want
to still read that _very_ file when your app is a dependency (without and
despite any path configuration in the parent app). To achieve this, you may:

__1.__ Use a module attribute as a _constant_:

```elixir
use PersistConfig
...
@path get_env(:path)
...
contents = File.read!(@path)
```

__2.__ Create a configuration file named, say, `config/persist_path.exs`:

```elixir
import Config

config :words_cache, path: "#{File.cwd!()}/assets/words.txt"
```

__3.__ In `mix.exs`, specify a package definition like this:

```elixir
def project do
  [
    app: :words_cache,
    ...
    deps: deps(),
    package: package(),
    ...
  ]
end
...
def deps do
  [
    {:persist_config, "~> 0.4", runtime: false}
  ]
end
...
defp package do
  [
    # NOTE:       ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓   ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓ ↓
    files: [..., "assets/words.txt", "config/persist*.exs"],
    maintainers: [...],
    licenses: [...],
    links: %{...}
  ]
end
```

#### Example 1

The current application name is in `@app` by default:

```elixir
use PersistConfig, files: ["config/persist_path.exs"]
...
@all_env get_all_env(@app)
@path get_env(:path)
```

#### Example 2

The current application name is in `@my_app` as an option:

```elixir
use PersistConfig, app: :my_app
...
@my_attr get_app_env(@my_app, :my_attr)
```

#### Example 3

You can use the macro `get_env/2` to retrieve configuration values at runtime
from either `config/config.exs` and friends or `config/runtime.exs`:

```elixir
use PersistConfig
...
defp level, do: get_env(:level, :all)
```