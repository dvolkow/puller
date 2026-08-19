defmodule Puller.WorkerTest do
  use ExUnit.Case, async: false
  alias Puller.Support.{TestApp, TestQueue, TestWorker, TestStorage}

  setup do
    TestQueue.clear()
    :ok
  end

  describe "worker pulls tasks" do
    test "processes a task and returns result" do
      TestQueue.put("https://example.com")

      # wait for worker:
      Process.sleep(2_000)

      assert TestStorage.state() == ["https://example.com"]
    end

    test "worker handles empty queue gracefully" do
      # empty queue is not problem:
      Process.sleep(2_000)
    end
  end
end
