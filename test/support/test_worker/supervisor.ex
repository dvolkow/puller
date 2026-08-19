defmodule Puller.Support.TestWorker.Supervisor do
  use Puller.Worker.Supervisor,
    worker: Puller.Support.TestWorker,
    size: 2
end
