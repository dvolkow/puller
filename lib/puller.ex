defmodule Puller do
  @moduledoc """
  Documentation for `Puller`.
  """

  def children(opts) do
    queue_list = Keyword.get(opts, :queues, [])
    worker_list = Keyword.get(opts, :workers, [])

    queue_children =
      Enum.flat_map(queue_list, fn queue_module ->
        supervisor = Module.concat(queue_module, Supervisor)

        [
          {supervisor, []}
        ]
      end)

    worker_children =
      Enum.map(worker_list, fn worker_module ->
        supervisor = Module.concat(worker_module, Supervisor)
        {supervisor, []}
      end)

    queue_children ++ worker_children
  end
end
