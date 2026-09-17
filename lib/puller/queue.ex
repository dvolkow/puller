defmodule Puller.Queue do
  defmacro __using__(opts) do
    queue = Keyword.fetch!(opts, :queue)

    quote location: :keep do
      @queue unquote(queue)
      use GenServer
      require Logger

      def start_link(opts) do
        name = Keyword.get(opts, :name)
        GenServer.start_link(__MODULE__, opts, name: name)
      end

      defdelegate put(url), to: Module.concat(@queue, Router)
      defdelegate get(), to: Module.concat(@queue, Router)
      defdelegate state(), to: Module.concat(@queue, Router)
      defdelegate clear(), to: Module.concat(@queue, Router)

      @impl true
      def init(opts) do
        id = opts |> Keyword.get(:id)

        Puller.Telemetry.event(:queue, :init, %{ts: DateTime.utc_now()}, %{
          id: id,
          module: __MODULE__
        })

        {:ok, %{queue: :queue.new(), queue_len: 0, id: id}}
      end

      @impl true
      def handle_cast({:put, url}, %{queue: queue, queue_len: queue_len} = state) do
        Puller.Telemetry.event(:queue, :enqueue, %{ts: DateTime.utc_now()}, %{
          module: __MODULE__
        })

        {:noreply, %{state | queue: :queue.in(url, queue), queue_len: queue_len + 1}}
      end

      @impl true
      def handle_call(:state, _from, state) do
        {:reply, %{queue_len: state.queue_len}, state}
      end

      @impl true
      def handle_call(:get, _from, state) do
        case :queue.out(state.queue) do
          {{:value, url}, new_queue} ->
            {:reply, {:ok, url}, %{state | queue: new_queue, queue_len: state.queue_len - 1}}

          {:empty, _empty_queue} ->
            {:reply, nil, state}
        end
      end

      @impl true
      def handle_call(:clear, _from, %{queue_len: queue_len} = state) do
        {:reply, queue_len, %{state | queue: :queue.new(), queue_len: 0}}
      end

      @impl true
      def terminate(reason, state) do
        Puller.Telemetry.event(:queue, :terminate, %{ts: DateTime.utc_now(), reason: reason}, %{
          id: state.id,
          module: __MODULE__
        })

        :ok
      end
    end
  end
end
