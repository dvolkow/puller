defmodule Puller.Worker do
  @callback callback(any()) :: nil | :ok
  @callback before_init(Keyword.t()) :: any()
  defmacro __using__(_opts) do
    quote location: :keep do
      @behaviour Puller.Worker
      use GenServer
      require Logger
      @timeout 1_000

      def start_link(opts) do
        name = Keyword.get(opts, :name)
        GenServer.start_link(__MODULE__, opts, name: name)
      end

      @impl true
      def init(opts) do
        id = opts |> Keyword.get(:id)
        meta = before_init(opts)
        Process.send_after(self(), :pull, @timeout)

        Puller.Telemetry.event(:worker, :init, %{ts: DateTime.utc_now()}, %{
          id: id,
          module: __MODULE__
        })

        {:ok, %{id: id, meta: meta}}
      end

      @impl true
      def handle_info(:pull, %{id: id, meta: meta} = state) do
        case callback(meta) do
          nil ->
            Process.send_after(self(), :pull, @timeout)

          :ok ->
            Process.send(self(), :pull, [])
        end

        {:noreply, state}
      end

      @impl true
      def handle_info(msg, state) do
        Logger.warning("unknown message: #{inspect(msg)}")
        {:noreply, state}
      end

      @impl true
      def terminate(reason, state) do
        Puller.Telemetry.event(:worker, :terminate, %{ts: DateTime.utc_now(), reason: reason}, %{
          id: state.id,
          module: __MODULE__
        })

        :ok
      end
    end
  end
end
