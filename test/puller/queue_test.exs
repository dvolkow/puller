defmodule Puller.QueueTest do
  use ExUnit.Case, async: false
  alias Puller.Support.TestQueue

  setup do
    TestQueue.clear()
    :ok
  end

  describe "put/1 and get/1" do
    test "puts and gets a url" do
      assert TestQueue.put("https://example.com") == :ok
      assert TestQueue.get() == {:ok, "https://example.com"}
    end

    test "returns nil when queue is empty" do
      assert TestQueue.get() == nil
    end

    test "handles multiple items" do
      urls = ["a", "b", "c"]
      Enum.each(urls, &TestQueue.put/1)

      assert TestQueue.get() == {:ok, "a"}
      assert TestQueue.get() == {:ok, "b"}
      assert TestQueue.get() == {:ok, "c"}
      assert TestQueue.get() == nil
    end
  end

  describe "state/0" do
    test "returns queue state" do
      assert TestQueue.state() == [{%{queue_len: 0}, 0}]

      TestQueue.put("test")
      assert TestQueue.state() == [{%{queue_len: 1}, 0}]
      TestQueue.clear()
    end
  end

  describe "clear/0" do
    test "clears the queue" do
      TestQueue.put("test")
      assert TestQueue.state() == [{%{queue_len: 1}, 0}]

      TestQueue.clear()
      assert TestQueue.state() == [{%{queue_len: 0}, 0}]
    end
  end
end
