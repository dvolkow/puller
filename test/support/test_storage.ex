defmodule Puller.Support.TestStorage do
  use GenServer

  def start_link(opts) do
    GenServer.start_link(__MODULE__, opts, name: __MODULE__)
  end

  def init(_init_arg) do
    {:ok, []}
  end

  def put(data) do
    GenServer.call(__MODULE__, {:put, data})
  end

  def state() do
    GenServer.call(__MODULE__, :state)
  end

  def handle_call({:put, data}, _from, state) do
    {:reply, data, [data | state]}
  end

  def handle_call(:state, _from, state) do
    {:reply, state, state}
  end
end
