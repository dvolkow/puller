defmodule Puller.Support.TestApp do
  use Application

  def start(_type, _args) do
    children =
      Puller.children(
        queues: [Puller.Support.TestQueue],
        workers: [Puller.Support.TestWorker]
      ) ++ [Puller.Support.TestStorage]

    opts = [
      strategy: :one_for_one,
      name: Puller.Support.TestApp.Supervisor
    ]

    Supervisor.start_link(children, opts)
  end
end
