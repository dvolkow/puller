defmodule Puller.Queue.Router do
  defmacro __using__(opts) do
    queue = Keyword.fetch!(opts, :queue)

    quote location: :keep do
      @queue unquote(queue)
      use GenServer
      require Logger

      def start_link(opts) do
        GenServer.start_link(__MODULE__, opts, name: __MODULE__)
      end

      @impl true
      def init(opts) do
        size = Keyword.get(opts, :size)

        {:ok, %{current: 0, size: size}}
      end

      @spec next() :: integer()
      def next() do
        GenServer.call(__MODULE__, :next)
      end

      @impl true
      def handle_call(:next, _from, state) do
        next = rem(state.current + 1, state.size)
        {:reply, next, %{state | current: next}}
      end

      @impl true
      def handle_call(:size, _from, %{size: size} = state) do
        {:reply, size, state}
      end

      @spec put(any()) :: :ok
      def put(data) do
        name =
          next()
          |> Module.concat(@queue, Supervisor).name()

        GenServer.cast(name, {:put, data})
      end

      @spec get() :: {:ok, any()} | nil
      def get() do
        name =
          next()
          |> Module.concat(@queue, Supervisor).name()

        GenServer.call(name, :get)
      end

      @spec state() :: [{map(), integer()}]
      def state() do
        size = GenServer.call(__MODULE__, :size)

        0..(size - 1)
        |> Enum.map(fn i ->
          Task.async(fn ->
            Module.concat(@queue, Supervisor).name(i)
            |> GenServer.call(:state)
          end)
        end)
        |> Enum.map(fn task -> Task.await(task) end)
        |> Enum.with_index()
      end

      @spec clear() :: [{integer(), integer()}]
      def clear() do
        size = GenServer.call(__MODULE__, :size)

        0..(size - 1)
        |> Enum.map(fn i ->
          Task.async(fn ->
            Module.concat(@queue, Supervisor).name(i)
            |> GenServer.call(:clear)
          end)
        end)
        |> Enum.map(fn task -> Task.await(task) end)
        |> Enum.with_index()
      end
    end
  end
end
