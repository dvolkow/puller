defmodule Puller.Support.TestQueue.Supervisor do
  use Puller.Queue.Supervisor, queue: Puller.Support.TestQueue, size: 1
end
