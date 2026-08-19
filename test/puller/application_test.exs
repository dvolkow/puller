defmodule Puller.ApplicationTest do
  use ExUnit.Case, async: false
  alias Puller.Support.TestApp

  test "starts supervisor tree" do
    children = Supervisor.which_children(Puller.Support.TestApp.Supervisor)

    assert Enum.any?(children, fn {id, _pid, _type, _modules} ->
             id |> to_string() |> String.contains?("Queue.Supervisor")
           end)

    assert Enum.any?(children, fn {id, _pid, _type, _modules} ->
             id |> to_string() |> String.contains?("Worker.Supervisor")
           end)
  end
end
