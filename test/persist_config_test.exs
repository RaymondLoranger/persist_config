defmodule PersistConfigTest do
  use ExUnit.Case, async: true
  use PersistConfig, app: :this_app

  # doctest PersistConfig

  @dummy_test1 get_env(:dummy_test1)
  @dummy_test2 get_env(:dummy_test2)
  @pi get_env(:pi)

  test "@this_app is the current application" do
    assert @this_app == :persist_config
  end

  test "compile-time assignment" do
    assert @dummy_test1 == :dummy_test1
    assert @dummy_test2 == :dummy_test2
    assert @pi == 3.14159265
  end

  # `use PersistConfig` persists the configurations in `config/persist*.exs`.
  test "config persisted by `use PersistConfig`" do
    assert get_env(:dummy_test1) == :dummy_test1
    refute get_env(:dummy_test1) == DUMMY_TEST1
    assert get_env(:dummy_test2) == :dummy_test2
  end

  # `mix test` loads the configurations in `config/config.exs`.
  test "config loaded by `mix test`" do
    all_env = get_all_env(@this_app)
    assert all_env[:speed_of_light_in_meters_per_second] == 299_792_458
    assert get_env(:speed_of_light_in_meters_per_second) == 299_792_458
  end

  # `runtime.exs` overrides `config/config.exs`.
  test "runtime config overrides build-time config" do
    assert get_env(:pi) == 3.14159265
  end

  test "get_env/2 and get_app_env/3 return defaults for missing keys" do
    assert get_env(:nonexistent_key) == nil
    assert get_env(:nonexistent_key, :fallback) == :fallback

    assert get_app_env(@this_app, :dummy_test1) == :dummy_test1
    assert get_app_env(@this_app, :nonexistent_key) == nil
    assert get_app_env(@this_app, :nonexistent_key, :fallback) == :fallback
  end
end
