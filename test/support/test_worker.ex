defmodule Puller.Support.TestWorker do
  use Puller.Worker,
    worker: Puller.Support.TestWorker

  alias Puller.Support.{TestQueue, TestStorage}

  @impl true
  def callback(_meta) do
    case TestQueue.get() do
      {:ok, data} ->
        Logger.debug("fetched test data #{inspect(data)} from TestQueue")
        TestStorage.put(data)
        :ok

      _ ->
        Logger.debug("fetched nil test data from TestQueue")
        nil
    end
  end

  @impl true
  def before_init(_opts) do
    nil
  end
end
