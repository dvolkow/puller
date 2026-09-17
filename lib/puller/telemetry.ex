defmodule Puller.Telemetry do
  require Logger
  use GenServer
  @ets_table :puller_telemetry

  def start_link(arg) do
    GenServer.start_link(__MODULE__, arg, name: __MODULE__)
  end

  def metrics do
    :ets.tab2list(@ets_table)
  end

  def fetch(metric) do
    case :ets.lookup(@ets_table, metric) do
      [{^metric, value}] -> value
      _ -> nil
    end
  end

  defp attach(name, event),
    do:
      :telemetry.attach(
        name,
        event,
        &Puller.Telemetry.handle_event/4,
        nil
      )

  @impl true
  def init(_arg) do
    :ets.new(
      @ets_table,
      [
        :named_table,
        :public,
        :set,
        {:read_concurrency, true},
        {:write_concurrency, true}
      ]
    )

    attach("init_w", [:puller, :worker, :init])
    attach("term_w", [:puller, :worker, :terminate])
    attach("init_q", [:puller, :queue, :init])
    attach("term_q", [:puller, :queue, :terminate])
    attach("enqueue", [:puller, :queue, :enqueue])
    {:ok, %{}}
  end

  @spec event(atom(), atom(), map(), map()) :: :ok
  def event(module, mode, measurements, meta) do
    :telemetry.execute(
      [:puller, module, mode],
      measurements,
      meta
    )
  end

  def handle_event([:puller, :worker, :init], %{ts: ts}, %{module: module, id: id}, _config) do
    safe_incr(:worker_inits)
    set({:worker_init, module, id}, ts)
  end

  def handle_event(
        [:puller, :worker, :terminate],
        measurements,
        %{module: module, id: id},
        _config
      ) do
    safe_incr(:worker_terminates)
    set({:worker_terminate, module, id}, measurements)
  end

  def handle_event([:puller, :queue, :init], %{ts: ts}, %{module: module, id: id}, _config) do
    safe_incr(:queue_inits)
    set({:queue_init, module, id}, ts)
  end

  def handle_event(
        [:puller, :queue, :terminate],
        measurements,
        %{module: module, id: id},
        _config
      ) do
    safe_incr(:queue_terminates)
    set({:queue_terminate, module, id}, measurements)
  end

  def handle_event(
        [:puller, :queue, :enqueue],
        %{ts: ts},
        %{module: module},
        _config
      ) do
    safe_incr(:enqueued_total)
    safe_incr({:enqueued, module})
    set({:last_enqueued, module}, ts)
  end

  defp safe_incr(metric, count \\ 1) do
    unless :ets.insert_new(@ets_table, {metric, count}) do
      :ets.update_counter(@ets_table, metric, {2, count})
    end
  end

  defp set(metric, value) do
    :ets.insert(@ets_table, {metric, value})
  end
end
